% ok!
% we will use separate chaining (each bucket is a list)
% we will keep the load factor under 0.5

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
    empty_hm__(N, I0, NextBucketList),
    BucketList = [[]|NextBucketList].

% An empty hash map has empty buckets
empty_hm(N, (Empty-N)) :-
    empty_hm__(N, 0, BL),
    arraybase_from_list(BL, Empty).

% oh boy. do we have typeclasses or interfaces or anything or ...a builtin hash??
% OH WE DO IT'S `term_hash`, "this predicate may be used to build hash tables" winning!!
% (definitely didn't look at MD5 and SHA-1 first and think about how to convert the hex string to an int...why would I do this)
% DOES NOT HANDLE DUPLICATES
% and mutates the input...
insert_hm__((HashMap-N), Key, Value) :-
    hash_term(Key, Hash),
    B is Hash mod N, % bucket ID
    print(B),
    array_get(B, Bucket, HashMap),
    array_set(B, [(Key-Value)|Bucket], HashMap).