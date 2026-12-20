:- use_module(library(readutil)).
:- use_module(library(strings)).
:- use_module(library(apply)).
% :- use_module(library(assoc)). % hehe (AVL tree-based according to docs!)
:- include("../utilities/HashMap.pl").

parse_input(Numbers) :-
    open("input.txt", read, Input),
    read_string(Input, _, Str), % read string to file, from https://www.swi-prolog.org/examples/usage/lines-as-list
    string_lines(Str, Lines),
    maplist(number_string, Numbers, Lines), % maplist(f, X, Y) is true if f(X_i) = Y_i for all i
    close(Input).

% this feels kinda like programming in the hs type system, is that relational also?

% anyway, time to actually solve the problem! (and hi future me, from AA1820 ONT-DFW 2026-12-19)

% Identify the three most common IDs in the list!
% This calls for an associative map, which I think I saw exists in some library when searching for maplist lol

% so in Haskell, I'd do this with map everything to (,1), then merge with ++.
% unfortunately, list_to_assoc states that "List must not contain duplicate keys".
% maybe here we can fold? with our combining function being if it's there add one, otherwise make it one

% foldl(:Goal, +List, +V0, -V)     goal is function, list is input, v0 is initial, v is output
% Goal(+ListValue, +Accumulator, +Output)

add_key(Key, Assoc, NewAssoc) :-
    get_assoc_hm(Key, Assoc, Value) -> put_assoc_hm(Key, Assoc, (Value + 1), NewAssoc); put_assoc_hm(Key, Assoc, 1, NewAssoc).

% from https://stackoverflow.com/a/27161196
take(N, _, Xs) :- N =< 0, !, N =:= 0, Xs = [].
take(_, [], []).
take(N, [X|Xs], [X|Ys]) :- M is N-1, take(M, Xs, Ys).

mul(A, B, AB) :- AB is A*B.

part1(Numbers, Answer) :-
    empty_assoc_hm(Empty),
    foldl(add_key, Numbers, Empty, Assoc),
    assoc_to_list_hm(Assoc, Pairs),
    sort(2, >=, Pairs, SortedPairs), % oop this is one indexed, we want the second element of the pair (occurrence count, not the actual number)
    take(3, SortedPairs, TopThree),
    pairs_keys(TopThree, TopThreeKeys),
    foldl(mul, TopThreeKeys, 1, Answer).

part2(Numbers, Answer) :-
    empty_assoc_hm(Empty),
    foldl(add_key, Numbers, Empty, Assoc),
    assoc_to_list_hm(Assoc, Pairs),
    sort(2, =<, Pairs, SortedPairs), % oop this is one indexed, we want the second element of the pair (occurrence count, not the actual number)
    take(3, SortedPairs, TopThree),
    pairs_keys(TopThree, TopThreeKeys),
    foldl(mul, TopThreeKeys, 1, Answer).

main() :-
    parse_input(Numbers), 
    part1(Numbers, Part1),
    write("Part 1: "),
    print(Part1),
    nl,
    part2(Numbers, Part2),
    write("Part 2: "),
    print(Part2).