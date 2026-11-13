#!/usr/bin/env bash
# Exit on any error, treat unset variables as error, and fail on pipe errors
set -euo pipefail
# set -x # for debugging: print each command before executing it

source ./utils.sh

################################################################################
# MAIN PROGRAM
################################################################################

clean
buildGarminIqApp
startGarminIqSimulator
startGarminIqApplication
