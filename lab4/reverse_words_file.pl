reverse_words_file(InFile, OutFile) :-
    open(InFile, read, In),
    open(OutFile, write, Out),
    repeat,
    ( read_line_to_string(In, Line),
      ( Line == end_of_file -> ! ;
        split_string(Line, " ", "", Ws),
        maplist(string_chars, Ws, CsList),
        maplist(reverse, CsList, RevCsList),
        maplist(string_chars, RevWs, RevCsList),
        atomic_list_concat(RevWs, ' ', NewLine),
        writeln(Out, NewLine),
        fail
      )
    ),
    close(In),
    close(Out).