% ok!
% we will use separate chaining (each bucket is a list)
% we will keep the load factor under 0.5

:- use_module(library(apply)).
:- use_module(library(lists)).

% Array implementation from https://stackoverflow.com/q/40630470
:- dynamic
    current_sample/1.

arraybase_from_list__set_arg_from_list([], _, _).
arraybase_from_list__set_arg_from_list([Head|Tail], I, ResArray) :-
    I1 is I+1,
    nb_setarg(I1, ResArray, Head),
    arraybase_from_list__set_arg_from_list(Tail, I1, ResArray).

arraybase_from_list(List, ResArray) :-
    length(List, L),
    functor(ResArray, custom_array_data, L),
    arraybase_from_list__set_arg_from_list(List, 0, ResArray ).

array_get(I, V, Arr) :-
    I0 is I+1,
    arg( I0, Arr, V ).

array_set(I, V, Arr) :-
    I0 is I+1,
    nb_setarg( I0, Arr, V ).

% Build an array of empty linked (normal) lists

% Internal helper (ha bucket list i'm so funny it becomes a bucket array later)
empty_hm__(B, B, []). % if we have reached the last bucket index we're done
empty_hm__(N, I, BucketList) :-
    I0 is I+1, % it **is**! we declare it to be! this is cool
    I < N, % I have NO IDEA why we have to assert this or how it could jump the pattern matching but like okay (when I said nonexistent lookup was fail this caused infinite loop)
    empty_hm__(N, I0, NextBucketList),
    BucketList = [[]|NextBucketList].

% An empty hash map has empty buckets
empty_hm(N, (Empty-N-0)) :-
    empty_hm__(N, 0, BL),
    arraybase_from_list(BL, Empty).

% Load factor
load_factor((_-0-_), 1).
load_factor((_-N-S), LF) :-
    LF is float(S) / float(N).

to_pairs_hm__((_-N-_), N, []).
to_pairs_hm__((HashMap-N-S), I, PairList) :-
    I0 is I+1,
    array_get(I, ThisBucket, HashMap),
    to_pairs_hm__((HashMap-N-S), I0, NextPairList),
    append(ThisBucket, NextPairList, PairList).

assoc_to_list_hm(HM, PairList) :-
    to_pairs_hm__(HM, 0, PairList).

list_to_hm(N, PairList, HM) :-
    empty_hm(N, Empty),
    foldl(put_pair_hm, PairList, Empty, HM).

id(A, A).

rehash_if_needed((OldHM-OldN-OldS), NewHM) :-
    load_factor((OldHM-OldN-OldS), LF),
    LF > 0.5 ->
        assoc_to_list_hm((OldHM-OldN-OldS), PairList), NewN is OldN * 2, list_to_hm(NewN, PairList, NewHM);
        id((OldHM-OldN-OldS), NewHM).

% Helper function to insert into a bucket (or replace if there already)
replace(K, V, [], [(K-V)]).
replace(K, V, [(K-_)|Y], [(K-V)|Y]).
replace(K, V, [(X-XV)|Y], [(X-XV)|Rest]) :-
    replace(K, V, Y, Rest).

% oh boy. do we have typeclasses or interfaces or anything or ...a builtin hash??
% OH WE DO IT'S `term_hash`, "this predicate may be used to build hash tables" winning!!
% (definitely didn't look at MD5 and SHA-1 first and think about how to convert the hex string to an int...why would I do this)
% and mutates the input...
put_assoc_hm_(Key, (HashMap-N-_), Value) :-
    hash_term(Key, Hash),
    B is Hash mod N,
    array_get(B, Bucket, HashMap),
    replace(Key, Value, Bucket, NewBucket), % ugh i think this time complexity is bad, we want to push to front if not there but we have no way of knowing that
    array_set(B, NewBucket, HashMap).
    % array_set(B, [(Key-Value)|Bucket], HashMap).

put_assoc_hm(Key, (HashMap-N-S), Value, NewHM) :-
    put_assoc_hm_(Key, (HashMap-N-S), Value),
    rehash_if_needed((HashMap-N-(S+1)), NewHM).

put_pair_hm((Key-Value), OldHM, NewHM) :-
    put_assoc_hm(Key, OldHM, Value, NewHM).

is_key(A, (A-_)).

fst((A-_), A).
snd((_-B), B).

head([H|_], H).
head([], _) :- fail.

get_assoc_hm(Key, (HashMap-N-_), Value) :-
    hash_term(Key, Hash),
    B is Hash mod N,
    array_get(B, Bucket, HashMap),
    include(is_key(Key), Bucket, Filtered),
    head(Filtered, Pair),
    snd(Pair, Value).

empty_assoc_hm(HM) :-
    empty_hm(100, HM).

test(HM3) :-
    empty_hm(1, HM),
    put_assoc_hm("hi", HM, 5, HM1),
    put_assoc_hm("there", HM1, 8, HM2),
    put_assoc_hm("bob", HM2, 12, HM3),
    get_assoc_hm("there", HM3, There),
    % get_assoc_hm(HM, "pickle", NotThere),
    assoc_to_list_hm(HM3, Pairs),
    print(There),
    % print(NotThere),
    print(Pairs).