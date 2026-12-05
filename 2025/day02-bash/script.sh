#!/bin/bash
input=$(<./input.txt)

ranges=$(echo $input | tr "," "\n")
result=0

for range in $ranges; do
  leftRangeStr=$(echo "$range" | cut -d'-' -f1)
  rightRangeStr=$(echo "$range" | cut -d'-' -f2)
  leftRange=$((leftRangeStr))
  rightRange=$((rightRangeStr))
  rangeSize=$((rightRange - leftRange))
  echo ""
  echo "$leftRange - $rightRange ($rangeSize)"

  for ((i=leftRange; i<=rightRange; i++)); do
    iStr=$i
    iLen=${#i}
    maxRepeatSize=$(( iLen / 2 ))
    isInvalid=0

    for ((j=1;j<=maxRepeatSize;j++)); do
      canFit=$((iLen % j))
      if [ "$canFit" != 0 ]; then
        continue
      fi

      part=${iStr:0:$j}
      nRepeats=$((iLen / j))
      correct=1
      # echo "checking $part repeated $nRepeats times for $i"

      for ((r=1; r<nRepeats; r++)); do
        toCheck=${iStr:r*j:$j}
        # echo "is $toCheck = $part?"

        if [ "$toCheck" != "$part" ]; then
          correct=0
          break
        fi
      done

      if [ "$correct" -eq 1 ]; then
        echo "$iStr is composed of repeated pattern $part times $nRepeats"
        result=$((result + i))
        break
      fi

    done
  done
done

echo "Sum: $result"