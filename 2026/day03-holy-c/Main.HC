// --- INPUT ---
U8 **grid;
I64 rows, cols;

U0 GetGridSize(U8 *input, I64 size) {
if (!input) {
    rows = 0;
    cols = 0;
    return;
  }
  
  I64 row_count = 0, col_count = 0, max_cols = 0;

  for (I64 i = 0; i < size; i++) {
    if (input[i] == '\n') {
      row_count++;
      if (col_count > max_cols) {
        max_cols = col_count;
      }

      col_count = 0;
    } else {
      col_count++;
    }
  }
  
  // Missing \n on final line
  if (col_count > 0) {
    row_count++;

    if (col_count > max_cols) {
      max_cols = col_count;
    }
  }

  rows = row_count;
  cols = max_cols;
}

U0 InitGrid() {
  I64 i;
  grid = MAlloc(rows * sizeof(U8 *));

  for (i = 0; i < rows; i++) {
    grid[i] = CAlloc(cols * sizeof(U8));
  }
}

U0 PrintGrid() {
  for (I64 r = 0; r < rows; r++) {
    for (I64 c = 0; c < cols; c++) {
      if (grid[r][c]) {
        "#";
      } else {
        ".";
      }
    }

    "\n";
  }
}

U0 ReadGrid(U8 *filename) {
  I64 size;

  U8 *input = FileRead(filename, &size);
  GetGridSize(input, size);
  "Grid: %dx%d\n", rows, cols;
  InitGrid;
  
  I64 row_idx = 0, col_idx = 0;

  for (I64 i = 0; i < size; i++) {
    if (input[i] == '\n') {
      row_idx++;
      col_idx = 0;
      continue;
    }

    if (input[i] == '#') {
      grid[row_idx][col_idx] = 1;
    }

    col_idx++;
  }
  // PrintGrid;
  Free(input);
}

// --- Solution 1 ---
U64 Min(U64 a, U64 b) {
  if (a < b) {
    return a;
  }

  return b;
}


U64 Solution1() {
  U8 value;
  U64 squareCount = 0, minExp = 0;

  for (U64 r = 0; r < rows - 1; r++) {
    for (U64 c = 0; c < cols - 1; c++) {
      // For every tree
      if (grid[r][c] != 1) {
        continue;
      }


      // For every square
      minExp = Min(rows - r, cols - c);
      for (U64 e = 1; e < minExp; e++) {
        // If the square edges are populated with trees
        if (grid[r + e][c]
         && grid[r + e][c + e]
         && grid[r][c + e]) {
          squareCount++;
        }
      }
    }
  }

  return squareCount;
}

// --- Solution 2 ---
U64 Max(U64 a, U64 b) {
  if (a > b) {
    return a;
  }

  return b;
}

U8 SafeLookup(U64 c, U64 r) {
  if (r >= rows || c >= cols) {
    return 0;
  }

  return grid[r][c];
}

U64 Solution2() {
  U64 output = 0, maxExp = 0, found = 0, f, re, ce, cp, rp;

  for (U64 r = 0; r < rows - 1; r++) {
    for (U64 c = 0; c < cols - 1; c++) {
      if (!grid[r][c]) {
        continue;
      }

      maxExp = Max(rows - r, cols - c);

      for (U64 e = 1; e < maxExp; e++) {
        for (U64 rot = 0; rot < e; rot++) {
          // [ce, re] is the -> vector
          // check for it, then += rotated 90, then += rotated 180.
          ce = e - rot;
          re = rot;

          // Some rotations can be out of bounds
          if (
            SafeLookup(c + ce, r + re) &&
            SafeLookup(c + ce - re, r + re + ce) &&
            SafeLookup(c - re, r + ce)) {
            output++;
          }
        }
      }
    }
  }

  return output;
}

// --- Run it ---
I32 Main(I32 argc, U8 **argv)
{
  ReadGrid(argv[1]);
  "Solution 1: %d\n", Solution1;
  "Solution 2: %d\n", Solution2;
  return 0;
}
