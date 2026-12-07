:- use_module(library(dcg/basics)).
:- use_module(library(clpq)).
:- initialization(main, main).

% Usage: swipl main.pl [input-file]  (defaults to input.txt)
main(Argv) :-
    ( Argv = [Path|_] -> true ; Path = 'input.txt' ),
    read_lines(Path, Lines),
    length(Lines, N),
    format("Lines: ~d~n", [N]),
    convlist(parse_line, Lines, Facts),
    maplist(constrain(Map), Facts),
    % Solution 1
    pos(Map, 'SHOVEL', X1, Y1),
    format("Solution 1: ~d,~d~n", [X1, Y1]),
    % Solution 2
    pos(Map, 'X', X2, Y2),
    format("Solution 2: ~d,~d~n", [X2, Y2]).

read_lines(Path, Lines) :-
    read_file_to_string(Path, S, []),
    string_lines(S, Lines).

% Parse a line into a fact; fails (with a warning) on lines that match no shape
parse_line(LineStr, Fact) :-
    string_codes(LineStr, Codes),
    phrase(line(Fact), Codes), !.
parse_line(LineStr, _) :-
    LineStr \== "",
    format(user_error, "Warning: unrecognized line: ~s~n", [LineStr]),
    fail.

% Line definitions
name(N) --> string_without(" ", Cs), { atom_codes(N, Cs) }.

line(at(Name, X, Y)) --> name(Name), " is at ", integer(X), ",", integer(Y).
line(offset_from(Target, DX, DY, Origin)) --> name(Target), " is ", integer(DX), ",", integer(DY), " from ", name(Origin).
line(is_between(Target, A, B)) --> name(Target), " is between ", name(A), " and ", name(B).

% Logic
% One X-Y variable pair per node, shared by every fact, so clpq solves all equations together.
pos(Map, T, X, Y) :- memberchk(T-(X-Y), Map).

constrain(Map, at(T, X, Y)) :-
    pos(Map, T, TX, TY), {TX = X, TY = Y}.
constrain(Map, offset_from(T, DX, DY, C)) :-
    pos(Map, T, TX, TY), pos(Map, C, CX, CY), {TX = CX + DX, TY = CY + DY}.
constrain(Map, is_between(M, A, B)) :-
    pos(Map, M, MX, MY), pos(Map, A, AX, AY), pos(Map, B, BX, BY), {2 * MX = AX + BX, 2 * MY = AY + BY}.
