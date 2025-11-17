:- dynamic train/3.

% Главный предикат
start :-
    (exists_file('trains_db.txt') -> see('trains_db.txt'), read_all_trains, seen ; true),
    menu.

% Чтение всех поездов из файла
read_all_trains :-
    at_end_of_stream, !.
read_all_trains :-
    read(Train),
    Train \= end_of_file,
    assertz(Train),
    read_all_trains.
read_all_trains.

% Меню
menu :-
    repeat,
    nl,
    writeln('=== Меню базы данных поездов ==='),
    writeln('1 - Просмотр расписания'),
    writeln('2 - Добавление записей'),
    writeln('3 - Удаление записей'),
    writeln('4 - Найти ближайший поезд до Москвы'),
    writeln('5 - Выход с сохранением'),
    write('Выберите пункт: '),
    read(Choice),
    process_choice(Choice), !.

process_choice(1) :- view_database, fail.
process_choice(2) :- add_records, fail.
process_choice(3) :- delete_records, fail.
process_choice(4) :- find_nearest_train, fail.
process_choice(5) :- save_and_exit.

% 1. Просмотр базы
view_database :-
    findall([Number, Destination, H, M], 
            train(Number, Destination, time(H, M)), 
            Trains),
    (   Trains = [] 
    ->  writeln('Расписание пусто.')
    ;   maplist(print_train, Trains),
        writeln('=== Конец расписания ===')
    ).

print_train([Number, Destination, H, M]) :-
    format('Поезд: ~w, Назначение: ~w, Отправление: ~02d:~02d~n', [Number, Destination, H, M]).

% 2. Добавление записей
add_records :-
    writeln('Для завершения введите stop.'),
    add_loop.

add_loop :-
    repeat,
    write('Введите номер поезда (или stop): '),
    read(Number),
    (Number == stop -> !;
     write('Введите пункт назначения: '),
     read(Destination),
     write('Введите время отправления в формате time(Часы, Минуты), например time(14,30): '),
     read(time(H, M)),
     assertz(train(Number, Destination, time(H, M))),
     format('Добавлен поезд: ~w, Назначение: ~w, Время: ~02d:~02d~n', [Number, Destination, H, M]),
     fail).

% 3. Удаление записей
delete_records :-
    writeln('Для завершения введите stop.'),
    delete_loop.

delete_loop :-
    repeat,
    write('Введите номер поезда для удаления (или stop): '),
    read(Number),
    (Number == stop -> !;
     (retractall(train(Number, _, _)) ->
         format('Удалён поезд с номером ~w~n', [Number])
     ;   writeln('Поезд с таким номером не найден.')),
     fail).

% 4. Найти ближайший поезд до Москвы
find_nearest_train :-
    write('Введите текущее время в формате time(Часы, Минуты): '),
    read(time(Hc, Mc)),
    time_to_minutes(time(Hc, Mc), CurrMin),
    findall((Delta, N, time(H, M)),
        (train(N, 'Москва', time(H, M)),
         time_to_minutes(time(H, M), TrainMin),
         Delta is (TrainMin - CurrMin + 1440) mod 1440),
        Trains),
    (Trains = [] ->
        writeln('Поездов до Москвы не найдено.')
    ; sort(Trains, Sorted),
      Sorted = [( _, Number, time(Hn, Mn)) | _],
      format('Ближайший поезд до Москвы: №~w, Время отправления ~02d:~02d~n', [Number, Hn, Mn])
    ).

time_to_minutes(time(H, M), Total) :-
    Total is H * 60 + M.

% 5. Сохранение и выход
save_and_exit :-
    tell('trains_db.txt'),
    save_all_trains,
    told,
    writeln('Данные сохранены, программа завершена.').

save_all_trains :-
    train(Number, Destination, Time),
    writeq(train(Number, Destination, Time)), write('.'), nl,
    fail.
save_all_trains.
