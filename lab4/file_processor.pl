process_file(InputFile, OutputFile) :-
    open(InputFile, read, In),
    open(OutputFile, write, Out),
    process_lines(In, Out),
    close(In),
    close(Out).

process_lines(In, Out) :-
    read_line_to_string(In, Line),
    (   Line == end_of_file
    ->  true
    ;   re_replace("ing"/g, "ed", Line, NewLine),
        writeln(Out, NewLine),
        process_lines(In, Out)
    ).
