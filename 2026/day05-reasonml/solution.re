module IntSet = Set.Make(Int);

type operation =
  | Press(int)
  | Multiply(int)
  | Divide(int)
  | Replace(int, int)
  | Octal
  | Backspace;

let parseOperation = operationString =>
  switch (
    [
      t => Scanf.sscanf_opt(t, "[*%d]%!", n => Multiply(n)),
      t => Scanf.sscanf_opt(t, "[/%d]%!", n => Divide(n)),
      t => Scanf.sscanf_opt(t, "[%d->%d]%!", (a, b) => Replace(a, b)),
      t => Scanf.sscanf_opt(t, "[%d]%!", n => Press(n)),
      t => Scanf.sscanf_opt(t, "[bksp]%!", Backspace),
      t => Scanf.sscanf_opt(t, "[oct]%!", Octal),
    ]
    |> List.find_map(parse => parse(operationString))
  ) {
  | Some(op) => op
  | None => failwith("unknown token: " ++ operationString)
  };

/* operations in the input */
let operations =
  In_channel.with_open_text(Sys.argv[1], In_channel.input_lines)
  |> List.hd
  |> String.split_on_char(' ')
  |> List.map(parseOperation);

/* replace every occurrence of `a` with `b` in the digits of `n` */
let replaceDigits = (n, a, b) =>
  Str.global_replace(Str.regexp_string(a), b, string_of_int(n));

let applyOperation = (num: int, op: operation) =>
  switch (op) {
  | Press(x) => int_of_string(string_of_int(num) ++ string_of_int(x))
  | Multiply(x) => num * x
  | Divide(x) => num / x
  | Replace(x, y) =>
    replaceDigits(num, string_of_int(x), string_of_int(y)) |> int_of_string
  | Octal => int_of_string(Printf.sprintf("%o", num))
  | Backspace => num / 10
  };

let rec reachableNumbersInSteps = (num: int, stepsLeft: int) =>
  switch (stepsLeft) {
  | 0 => [num]
  | _ => [
      num,
      ...operations
         |> List.concat_map(op =>
              reachableNumbersInSteps(applyOperation(num, op), stepsLeft - 1)
            ),
    ]
  };

let solution1 =
  reachableNumbersInSteps(0, 3)
  |> List.sort_uniq(Int.compare)
  |> List.fold_left((+), 0);

let operationIsPossible = (num: int, op: operation) =>
  switch (op) {
  | Press(x) => num <= 999
  | Multiply(x) => num * x <= 9999
  | Divide(x) => num > 0
  | Replace(x, _) =>
    replaceDigits(num, string_of_int(x), "") != string_of_int(num)
  | Octal => int_of_string(Printf.sprintf("%o", num)) <= 9999
  | Backspace => num > 0
  };

let reachableNumbers = () => {
  let rec visit = (visited, num) =>
    if (IntSet.mem(num, visited)) {
      visited;
    } else {
      let nextNumbers =
        operations
        |> List.filter(operationIsPossible(num))
        |> List.map(op => applyOperation(num, op));

      List.fold_left(visit, IntSet.add(num, visited), nextNumbers);
    };

  visit(IntSet.empty, 0) |> IntSet.elements;
};

let solution2 =
  reachableNumbers() |> List.sort_uniq(Int.compare) |> List.fold_left((+), 0);

let () = Printf.printf("solution1: %d\n", solution1);
let () = Printf.printf("solution2: %d\n", solution2);
