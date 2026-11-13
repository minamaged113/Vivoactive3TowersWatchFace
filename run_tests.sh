#!/usr/bin/env bash
# Exit on any error, treat unset variables as error, and fail on pipe errors
set -euo pipefail
# set -x # for debugging: print each command before executing it

source ./utils.sh

runTests () {
    println YELLOW "🧪 Starting test run"
    
    # Capture both stdout and stderr from monkeydo
    local test_output
    test_output=$("$MONKEYDO_EXECUTABLE" $APPLICATION_BINARY $DEVICE_NAME -t 2>&1) || true
    
    # Print the output so you can still see the test results in your terminal
    echo "$test_output"
    
    # Check if the output explicitly confirms zero failures and zero errors
    if echo "$test_output" | grep -q "failed=0, errors=0"; then
        println GREEN "✅ Tests passed successfully."
        return 0
    else
        println RED "❌ ERROR: Tests failed or encountered errors."
        return 1
    fi
}

clean
buildGarminIqApp
startGarminIqSimulator
# startGarminIqApplication &
# sleep 5
# SIM_APP_PID=$!

# # 2. Dynamically wait until the simulator is fully responsive (listening on port 1234)
# println YELLOW "⏳ Waiting for simulator and app to become ready..."
# TIMEOUT=30
# ELAPSED=0
# READY=false

# while [ $ELAPSED -lt $TIMEOUT ]; do
#     # Check if port 1234 is open and listening
#     if nc -z localhost 1234 2>/dev/null || lsof -i :1234 -P -n 2>/dev/null | grep -q LISTEN; then
#         READY=true
#         break
#     fi
#     sleep 1
#     ELAPSED=$((ELAPSED + 1))
# done

# if [ "$READY" = false ]; then
#     println RED "❌ ERROR: Simulator startup timed out after ${TIMEOUT} seconds."
#     exit 1
# fi

# Run tests and capture failure if any
if runTests; then
    println GREEN "🎉 All pipeline steps completed successfully!"
else
    println RED "💥 Pipeline failed during testing."
    exit 1
fi