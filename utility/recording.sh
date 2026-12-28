#!/bin/bash
# Maintainer: Jaewoong Lee <jaewoong@unist.ac.kr>
# Purpose:
#   Record mic and system audio, then save mixed.wav alongside the originals.
# Usage:
#   utility/recording.sh                       # Press Ctrl+C once to finish.
#   utility/recording.sh --mix SESSION_DIR     # Mix an existing recording.
#   MIC_GAIN_DB=6 utility/recording.sh --mix SESSION_DIR
set -euo pipefail
IFS=$'\n\t'

readonly AUDIOREC_BIN="/opt/homebrew/bin/audiorec"
readonly FFMPEG_BIN="/opt/homebrew/bin/ffmpeg"
readonly RECORDING_DIR="/Users/fumire/Library/CloudStorage/Dropbox/00_File_request"

die() {
    echo "Error: $*" >&2
    exit 1
}

if [[ "$#" == 1 && ( "$1" == -h || "$1" == --help ) ]]; then
    echo "Usage: $0 [--mix SESSION_DIR]  (optional: MIC_GAIN_DB=6)"
    exit 0
fi

readonly gain_db="${MIC_GAIN_DB:-0}"
[[ "$gain_db" =~ ^[+-]?[0-9]+([.][0-9]+)?$ ]] || die "MIC_GAIN_DB must be numeric."

if (( $# == 0 )); then
    session=$(date +%Y%m%d-%H%M%S)
    dir="$RECORDING_DIR/$session"
    mkdir -p "$RECORDING_DIR"
    mkdir "$dir"  # Never reuse another recording's folder.

    # Let the foreground recorder handle Ctrl+C and finish both WAV headers.
    trap ':' INT
    "$AUDIOREC_BIN" record -o "$RECORDING_DIR" -session-name "$session"
    trap - INT
elif [[ "$#" == 2 && "$1" == --mix && -n "$2" ]]; then
    dir=$2
else
    die "Usage: $0 [--mix SESSION_DIR]"
fi

cd -- "$dir"
[[ ! -e mixed.wav && ! -L mixed.wav ]] || die "Refusing to overwrite $PWD/mixed.wav"
for track in mic.wav system.wav; do
    [[ -s "$track" && -f "$track" ]] || die "Missing or empty track: $PWD/$track"
done

# Keep stereo system audio and center the mono mic. Preserve the longer tail.
tmp=$(mktemp .mixed.XXXXXXXX)
trap 'rm -f -- "$tmp"' EXIT
"$FFMPEG_BIN" -nostdin -loglevel error -xerror -abort_on empty_output -y \
    -i mic.wav -i system.wav \
    -filter_complex "
        [0:a]aresample=48000,pan=stereo|c0=c0|c1=c0,volume=${gain_db}dB[mic];
        [1:a]aformat=sample_rates=48000:channel_layouts=stereo[sys];
        [mic][sys]amix=inputs=2:duration=longest:normalize=0,
        alimiter=limit=0.89:level=0:latency=1[out]" \
    -map '[out]' -c:a pcm_s16le -rf64 auto -f wav "$tmp"

mv -n "$tmp" mixed.wav
[[ ! -e "$tmp" ]] || die "Could not save $PWD/mixed.wav"
trap - EXIT
printf 'Saved mix: %s/mixed.wav\n' "$PWD"
