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
    (Train = train(Number, Destination, time(H, M)) ->
        assertz(train(Number, Destination, time(H, M)))
    ;
        true
    ),
    read_all_trains.
read_all_trains.

% Преобразование времени в минуты
time_to_minutes(time(Hours, Minutes), TotalMinutes) :-
    integer(Hours), integer(Minutes), % Проверяем, что целые числа
    TotalMinutes is Hours * 60 + Minutes.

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
     write('Введите часы отправления (0-23): '),
     read(H),
     write('Введите минуты отправления (0-59): '),
     read(M),
     (integer(H), integer(M), H >= 0, H =< 23, M >= 0, M =< 59 ->
         assertz(train(Number, Destination, time(H, M))),
         format('Добавлен поезд: ~w, Назначение: ~w, Время: ~02d:~02d~n', [Number, Destination, H, M])
     ;
         writeln('Ошибка: неверное время! Часы (0-23), Минуты (0-59)')
     ),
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
    writeln('Введите текущее время:'),
    write('Часы (0-23): '), read(Hc),
    write('Минуты (0-59): '), read(Mc),
    (integer(Hc), integer(Mc), Hc >= 0, Hc =< 23, Mc >= 0, Mc =< 59 ->
        time_to_minutes(time(Hc, Mc), CurrMin),
        
        % Находим все поезда до Москвы (с исправлением формата)
        findall(Delta-train(Number, time(H, M)),
            (train(Number, 'Москва', Time),
             fix_time_format(Time, time(H, M)), % Исправляем формат времени
             integer(H), integer(M),
             time_to_minutes(time(H, M), TrainMin),
             Delta is (TrainMin - CurrMin + 1440) mod 1440),
            Trains),
        
        (Trains = [] ->
            writeln('Поездов до Москвы не найдено.'),
            % Покажем какие поезда вообще есть в базе
            findall(Number-Destination-Time, 
                   train(Number, Destination, Time), 
                   AllTrains),
            (AllTrains = [] -> 
                writeln('База данных пуста.')
            ; 
                writeln('Доступные поезда:'),
                forall(member(N-D-T, AllTrains), 
                       format('  ~w: ~w в ~w~n', [N, D, T]))
            )
        ; 
            keysort(Trains, Sorted),
            Sorted = [NearestTime-train(Number, time(Hn, Mn)) | _],
            
            HoursLeft is NearestTime // 60,
            MinutesLeft is NearestTime mod 60,
            
            format('Ближайший поезд до Москвы: №~w~n', [Number]),
            format('Время отправления: ~02d:~02d~n', [Hn, Mn]),
            (NearestTime =:= 0 ->
                writeln('Поезд отправляется сейчас!')
            ; NearestTime < 60 ->
                format('Отправляется через: ~d минут~n', [NearestTime])
            ;
                format('Отправляется через: ~d ч ~02d мин~n', [HoursLeft, MinutesLeft])
            )
        )
    ;
        writeln('Ошибка: неверное время! Часы (0-23), Минуты (0-59)')
    ).

% Исправление формата времени (если сохранено с плавающей точкой)
fix_time_format(time(H, M), time(H_fixed, M_fixed)) :-
    (float(H) -> H_fixed is round(H * 100) ; H_fixed = H),
    (float(M) -> M_fixed is round(M * 100) ; M_fixed = M).

% 5. Сохранение и выход
save_and_exit :-
    tell('trains_db.txt'),
    save_all_trains,
    told,
    writeln('Данные сохранены, программа завершена.').

save_all_trains :-
    train(Number, Destination, time(H, M)),
    integer(H), integer(M), % Сохраняем только целые числа
    writeq(train(Number, Destination, time(H, M))), write('.'), nl,
    fail.
save_all_trains.