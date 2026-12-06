#!/bin/bash
# Usage: ./run.sh [input-file]  (defaults to input.txt)
set -e
# Build first so the timing excludes compilation
mkdir -p .zig-cache
zig build-exe main.zig -O ReleaseFast -femit-bin=.zig-cache/main
start=$(date +%s%N)
.zig-cache/main "${1:-input.txt}"
ns=$(( $(date +%s%N) - start ))
printf "Time: %d.%03d ms\n" $(( ns / 1000000 )) $(( ns / 1000 % 1000 ))
