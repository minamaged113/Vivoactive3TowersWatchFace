#!/usr/bin/env bash
# Exit on any error, treat unset variables as error, and fail on pipe errors
set -euo pipefail
# set -x # for debugging: print each command before executing it

# Dynamic path resolution to current directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# SDK Configuration (Defaults to common macOS path, but allows override via environment variable)
SDK_VERSION="connectiq-sdk-mac-7.3.1-2024-09-23-df7b5816a"
SDK_TOOLS_PATH="${SDK_TOOLS_PATH:-${HOME}/Library/Application Support/Garmin/ConnectIQ/Sdks/${SDK_VERSION}/bin}"

DEVICE_NAME="vivoactive3"
BINARY_DIR="$SCRIPT_DIR/bin"
APPLICATION_BINARY="$BINARY_DIR/towers.prg"

println () {
    local color_name="$1"
    local message="$2"
    local RESET=$(tput sgr0)

    local color=""
    case "${color_name^^}" in
        BLACK)          color=$(tput setaf 0);;
        RED)            color=$(tput setaf 1);;
        GREEN)          color=$(tput setaf 2);;
        YELLOW)         color=$(tput setaf 3);;
        LIME_YELLOW)    color=$(tput setaf 190);;
        POWDER_BLUE)    color=$(tput setaf 153);;
        BLUE)           color=$(tput setaf 4);;
        MAGENTA)        color=$(tput setaf 5);;
        CYAN)           color=$(tput setaf 6);;
        WHITE)          color=$(tput setaf 7);;
        BRIGHT)         color=$(tput bold);;
        NORMAL)         color=$(tput sgr0);;
        BLINK)          color=$(tput blink);;
        REVERSE)        color=$(tput smso);;
        UNDERLINE)      color=$(tput smul);;
        *)              color="";
    esac

    printf "%s%s%s\n" "$color" "$message" "$RESET"
}

setGarminIqDeveloperKey () {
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
        println RED "ERROR: Garmin developer key not found!"
        printf "Please place 'developer_key' in the project root, parent directory, or set DEV_KEY_PATH.\n"
        exit 1
    fi

    println YELLOW "🔑 Using developer key: $DEV_KEY"
}

clean () {
    println YELLOW "🧹 Removing old build artifacts..."
    rm -rf $BINARY_DIR
}

buildGarminIqApp () {
    println YELLOW "🔨 Building WatchFace for simulator..."
    mkdir -p $BINARY_DIR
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
    #   -jar    This is the path to the actual compiler
    #           executable provided by the Garmin SDK.
    #
    #   -o      Output. Specifies the name and location of the resulting
    #           executable file. Garmin watch apps use the .prg
    #           extension.
    #
    #   -f      Jungle File. This is the project configuration file.
    #           It tells the compiler where your source code and
    #           resources are located and how to handle different device
    #           targets.
    #
    #   -y      Developer Key. Points to your private security key.
    #           Garmin requires all binaries to be signed with this key
    #           to run on devices or the simulator.
    #
    #   -d      Device ID. Tells the compiler to build specifically for the
    #           vivoactive3 target.
    #
    #   -w      Warnings. Enables compiler warnings, which is a best practice for
    #           catching potential issues like type mismatches or deprecated API usage.
    java \
        -Xms1g \
        -Dfile.encoding=UTF-8 \
        -Dapple.awt.UIElement=true \
        -jar "$SDK_TOOLS_PATH/monkeybrains.jar" \
        -o $APPLICATION_BINARY \
        -f "$SCRIPT_DIR/monkey.jungle" \
        -y $DEV_KEY \
        -d $DEVICE_NAME \
        -w
}

startGarminIqSimulator () {
    println YELLOW "⬆️ Starting Garmin IQ Simulator..."
    # println YELLOW "$SDK_TOOLS_PATH"

    # Start simulator in the background and capture its PID
    # Kill any lingering simulator processes before running
    pkill -9 connectiq || true
    "$SDK_TOOLS_PATH/connectiq" &
    SIM_PID=$!
    println POWDER_BLUE "Simulator PID: $SIM_PID"
    # Ensure the simulator is killed when the script exits or is interrupted
    trap "kill $SIM_PID 2>/dev/null" EXIT

    # Polling loop to wait for the simulator to become ready
    println POWDER_BLUE "Waiting for simulator to become ready\n"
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
        println YELLOW "✅ Simulator is ready!.\n"
    fi
}


startGarminIqApplication () {
    println YELLOW "✅ Starting Garmin IQ Application: ($APPLICATION_BINARY) for: ($DEVICE_NAME)\n"
    "$SDK_TOOLS_PATH/monkeydo" $APPLICATION_BINARY $DEVICE_NAME
}


################################################################################
# MAIN PROGRAM
################################################################################

setGarminIqDeveloperKey
clean
buildGarminIqApp
startGarminIqSimulator
startGarminIqApplication
