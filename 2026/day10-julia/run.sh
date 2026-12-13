#!/bin/bash
# Usage: ./run.sh [input-file]  (defaults to input.txt)
set -e
# Julia compiles just-in-time, so this timing includes startup and compilation
start=$(date +%s%N)
julia --project=. main.jl "${1:-input.txt}"
ns=$(( $(date +%s%N) - start ))
printf "Time: %d.%03d ms\n" $(( ns / 1000000 )) $(( ns / 1000 % 1000 ))
