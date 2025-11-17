mirror(nil, nil).
mirror(t(Value, Left, Right), t(Value, MirrorRight, MirrorLeft)) :-
    mirror(Left, MirrorLeft),
    mirror(Right, MirrorRight).

pretty_print(Tree) :-
    pretty_print(Tree, 0).

pretty_print(nil, _) :- !.
pretty_print(t(Value, Left, Right), IndentLevel) :-
    NextIndent is IndentLevel + 4,
    pretty_print(Right, NextIndent),
    tab(IndentLevel), write(Value), nl,
    pretty_print(Left, NextIndent).