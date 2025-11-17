edge(a, b, 5).
edge(b, a, 5).
edge(a, c, 3).
edge(c, a, 3).
edge(b, c, 6).
edge(c, b, 6).
edge(b, d, 11).
edge(d, b, 11).

all_nodes(Nodes) :-
    setof(Node, N^W^(edge(Node, N, W); edge(N, Node, W)), Nodes).

shortest_path(Start, End, Path, Distance) :-
    shortest_path_recursive(Start, End, [Start], 0, Path, Distance).

shortest_path_recursive(Node, Node, PathAcc, DistAcc, PathAcc, DistAcc).
shortest_path_recursive(Current, End, Visited, DistAcc, Path, Distance) :-
    edge(Current, Next, W),
    \+ member(Next, Visited),
    NewDistAcc is DistAcc + W,
    shortest_path_recursive(Next, End, [Next|Visited], NewDistAcc, Path, Distance).

minimal_distance(Start, End, MinDistance) :-
    findall(Dist, shortest_path(Start, End, _, Dist), Dists),
    min_list(Dists, MinDistance).

diameter(Diameter) :-
    all_nodes(Nodes),
    findall(D, (
        member(A, Nodes),
        member(B, Nodes),
        A \= B,
        minimal_distance(A, B, D)
    ), Distances),
    max_list(Distances, Diameter).
