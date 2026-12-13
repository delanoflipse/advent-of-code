#!/bin/bash
# Usage: ./run.sh [input-file]  (defaults to input.txt)
set -e
# Compile first so the timing excludes compilation
raco make main.rkt
start=$(date +%s%N)
racket main.rkt "${1:-input.txt}"
ns=$(( $(date +%s%N) - start ))
printf "Time: %d.%03d ms\n" $(( ns / 1000000 )) $(( ns / 1000 % 1000 ))
