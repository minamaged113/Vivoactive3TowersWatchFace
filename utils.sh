#!/usr/bin/env bash
set -euo pipefail

# Dynamic path resolution to current directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# SDK Configuration (Defaults to common macOS path, but allows override via environment variable)
SDK_VERSION="connectiq-sdk-mac-7.3.1-2024-09-23-df7b5816a"
SDK_TOOLS_PATH="${SDK_TOOLS_PATH:-${HOME}/Library/Application Support/Garmin/ConnectIQ/Sdks/${SDK_VERSION}/bin}"
MONKEYDO_EXECUTABLE="$SDK_TOOLS_PATH/monkeydo"
CONNECT_IQ_SIMULATOR="$SDK_TOOLS_PATH/connectiq"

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

verifyMonkeyDoCommand () {
    if [ ! -f "$MONKEYDO_EXECUTABLE" ]; then
        println RED "❌ ERROR: monkeydo executable not found at '$MONKEYDO_EXECUTABLE'. Please verify SDK_TOOLS_PATH and SDK_VERSION."
        exit 1
    fi
    if [ ! -x "$MONKEYDO_EXECUTABLE" ]; then
        println RED "❌ ERROR: monkeydo executable at '$MONKEYDO_EXECUTABLE' is not executable. Please check permissions (chmod +x)."
        exit 1
    fi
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
        println RED "❌ ERROR: Garmin developer key not found!"
        printf "Please place 'developer_key' in the project root, parent directory, or set DEV_KEY_PATH.\n"
        exit 1
    fi

    println YELLOW "🔑 Using developer key: $DEV_KEY"
}

startGarminIqSimulator () {
    println YELLOW "⬆️ Starting Garmin IQ Simulator..."
    # println YELLOW "$SDK_TOOLS_PATH"

    # Start simulator in the background and capture its PID
    # Kill any lingering simulator processes before running
    killall "ConnectIQ" 2>/dev/null || true
    sleep 1
    pkill -f "connectiq" 2>/dev/null || true
    sleep 1
    
    "$CONNECT_IQ_SIMULATOR" &
    local SIM_PID=$!
    println POWDER_BLUE "Simulator PID: $SIM_PID"
    # Ensure the simulator is killed when the script exits or is interrupted
    trap "kill $SIM_PID 2>/dev/null; killall 'ConnectIQ' 2>/dev/null || true" EXIT

    # Polling loop to wait for the simulator to become ready
    println POWDER_BLUE "Waiting for simulator to become ready"
    local TIMEOUT=30
    local ELAPSED=0
    local READY=false
    local DETECTED_PORT=""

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
        println RED "❌ ERROR: Simulator startup timed out after ${TIMEOUT} seconds or port could not be detected."
        exit 1
    else
        println YELLOW "✅ Simulator is ready!.\n"
    fi
}

clean () {
    println YELLOW "🧹 Removing old build artifacts..."
    rm -rf $BINARY_DIR
}

startGarminIqApplication () {
    println YELLOW "✅ Starting Garmin IQ Application: ($APPLICATION_BINARY) for: ($DEVICE_NAME)"
    "$SDK_TOOLS_PATH/monkeydo" $APPLICATION_BINARY $DEVICE_NAME
}

buildGarminIqApp () {
    println YELLOW "🔨 Building WatchFace for simulator..."
    mkdir -p $BINARY_DIR
    monkeyc \
        -o $APPLICATION_BINARY \
        -d $DEVICE_NAME \
        -f monkey.jungle \
        -y "$DEV_KEY" \
        -t \
        -w
}

################################################################################
# Common execution
################################################################################

verifyMonkeyDoCommand
setGarminIqDeveloperKey
