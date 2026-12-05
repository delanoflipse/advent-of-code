#!/bin/sh
# Usage: ./run.sh [input-file]  (defaults to input.txt)
set -e
refmt --print ml solution.re > /tmp/sol.ml
ocaml -I +str str.cma /tmp/sol.ml "${1:-input.txt}"
