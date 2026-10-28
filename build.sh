#!/usr/bin/env bash
# Exit on any error, treat unset variables as error, and fail on pipe errors
set -euo pipefail
# set -x # for debugging: print each command before executing it

# Dynamic path resolution
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Developer Key Resolution
# Check potential locations in order of preference:
# 1. Environment variable override
# 2. Project root directory
# 3. Parent directory (legacy default)

DEV_KEY="${GARMIN_DEVELOPER_KEY_PATH:-}"

if [ -z "$DEV_KEY" ]; then
    if [ -f "$SCRIPT_DIR/developer_key" ]; then
        DEV_KEY="$SCRIPT_DIR/developer_key"
    elif [ -f "$SCRIPT_DIR/../developer_key" ]; then
        DEV_KEY="$SCRIPT_DIR/../developer_key"
    fi
fi

if [ -z "$DEV_KEY" ] || [ ! -f "$DEV_KEY" ]; then
    printf "Error: Garmin developer key not found!\n"
    printf "Please place 'developer_key' in the project root, parent directory, or set DEV_KEY_PATH.\n"
    exit 1
fi

printf "Using developer key: %s\n" "$DEV_KEY"

# SDK Configuration (Defaults to common macOS path, but allows override via environment variable)
SDK_VERSION="connectiq-sdk-mac-7.3.1-2024-09-23-df7b5816a"
SDK_TOOLS_PATH="${SDK_TOOLS_PATH:-${HOME}/Library/Application Support/Garmin/ConnectIQ/Sdks/${SDK_VERSION}/bin}"

printf "Removing old build artifacts...\n"
rm -rf bin

printf "Building WatchFace for simulator...\n"
mkdir -p bin

# Java Virtual Machine (JVM) Arguments
#   java: Starts the Java Runtime Environment. The Garmin compiler is a Java
#       application.
#   -Xms1g: Sets the initial Java heap size to 1 Gigabyte. This ensures the
#       compiler has enough memory to process your project resources and code.
#   -Dfile.encoding=UTF-8: Forces the compiler to use UTF-8 encoding when
#       reading source files, preventing issues with special characters.
#   -Dapple.awt.UIElement=true: A macOS-specific flag. It prevents the Java
#       "coffee cup" icon from appearing in your Dock while the compilation
#       runs.

# Monkey C Compiler Arguments
#   -jar .../monkeybrains.jar: This is the path to the actual compiler
#                           executable provided by the Garmin SDK.
#   -o bin/towers.prg: Output. Specifies the name and location of the resulting
#                   executable file. Garmin watch apps use the .prg
#                   extension.
#   -f .../monkey.jungle: Jungle File. This is the project configuration file.
#                       It tells the compiler where your source code and
#                       resources are located and how to handle different device
#                       targets.
#   -y .../developer_key: Developer Key. Points to your private security key.
#                       Garmin requires all binaries to be signed with this key
#                       to run on devices or the simulator.
#   -d vivoactive3: Device ID. Tells the compiler to build specifically for the
#                   vivoactive3 target.
#   -w: Warnings. Enables compiler warnings, which is a best practice for
#       catching potential issues like type mismatches or deprecated API usage.
java \
    -Xms1g \
    -Dfile.encoding=UTF-8 \
    -Dapple.awt.UIElement=true \
    -jar "$SDK_TOOLS_PATH/monkeybrains.jar" \
    -o bin/towers.prg \
    -f "$SCRIPT_DIR/monkey.jungle" \
    -y $DEV_KEY \
    -d vivoactive3 \
    -w

printf "Starting simulator...\n"
printf "$SDK_TOOLS_PATH\n"

# Start simulator in the background and capture its PID
# Kill any lingering simulator processes before running
pkill -9 connectiq || true
"$SDK_TOOLS_PATH/connectiq" &
SIM_PID=$!
echo "Simulator PID: $SIM_PID"

# Ensure the simulator is killed when the script exits or is interrupted
trap "kill $SIM_PID 2>/dev/null" EXIT

# Polling loop to wait for the simulator to become ready
printf "Waiting for simulator to become ready\n"
TIMEOUT=30
ELAPSED=0
READY=false

while [ $ELAPSED -lt $TIMEOUT ]; do
    # Check using netcat, and lsof
    if nc -z localhost 1234 2>/dev/null || lsof -i :1234 -P -n 2>/dev/null | grep -q LISTEN; then
        READY=true
        break
    fi

    # Fallback if netcat/lsof aren't available, check if the process exists and wait a short interval
    sleep 1
    ELAPSED=$((ELAPSED + 1))
    printf "."
done
echo ""
if [ "$READY" = false ]; then
    printf "WARNING: Simulator startup check timed out after %d seconds, proceeding anyway...\n" "$TIMEOUT"
else
    printf "Simulator is ready!.\n"
fi


"$SDK_TOOLS_PATH/monkeydo" bin/towers.prg vivoactive3