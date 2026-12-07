#!/bin/bash
# Usage: ./run.sh [input-file]  (defaults to input.txt)
set -e
start=$(date +%s%N)
swipl -O main.pl "${1:-input.txt}"
ns=$(( $(date +%s%N) - start ))
printf "Time: %d.%03d ms\n" $(( ns / 1000000 )) $(( ns / 1000 % 1000 ))
