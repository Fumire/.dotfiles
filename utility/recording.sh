#!/bin/bash
# Maintainer: Jaewoong Lee <jaewoong@unist.ac.kr>
# Purpose:
#   Record macOS audio with audiorec and save the recordings to Dropbox.
# Usage:
#   utility/recording.sh
# Notes:
#   Press Ctrl+C to stop recording.
set -euo pipefail
IFS=$'\n\t'

readonly AUDIOREC_BIN="/opt/homebrew/bin/audiorec"
readonly RECORDING_DIR="/Users/fumire/Library/CloudStorage/Dropbox/00_File_request"
"$AUDIOREC_BIN" record -o "$RECORDING_DIR"
