% VLKNO Game Implementation in Prolog

% --- GAME IMPLEMENTATION ---

% Menu Implementation
play :-
    write('Welcome to VLKNO!'), nl,
    main_menu.

% Main Menu
main_menu :-
    write('Please select an option:'), nl,
    write('1. Start Game'), nl,
    write('2. Select Board Size'), nl,
    write('3. Set Rules'), nl,
    write('4. Exit'), nl,
    read(Choice),
    handle_menu_choice(Choice).

% Handle Menu Choices
handle_menu_choice(1) :-
    board_size(Size),
    initialize_board(Size, Board),
    place_pawns(Board, Size, UpdatedBoard),
    draw_board(UpdatedBoard),
    game_loop(UpdatedBoard, player2, true). % Start the game with Player B and the first move flag

% Size Setting
select_board_size :-
    write('Select the board size:'), nl,
    write('1. Small (5x5)'), nl,
    write('2. Medium (7x7)'), nl,
    write('3. Large (9x9)'), nl,
    read(Choice),
    (   Choice == 1 -> retractall(board_size(_)), assert(board_size(5)), write('Board size set to Small (5x5).'), nl
    ;   Choice == 2 -> retractall(board_size(_)), assert(board_size(7)), write('Board size set to Medium (7x7).'), nl
    ;   Choice == 3 -> retractall(board_size(_)), assert(board_size(9)), write('Board size set to Large (9x9).'), nl
    ;   write('Invalid choice. Returning to main menu.'), nl
    ).

% Rules Setting
set_rules :-
    write('Set the game rules:'), nl,
    write('1. Standard Rules'), nl,
    write('2. Advanced Rules'), nl,
    read(Choice),
    (   Choice == 1 -> write('Rules set to Standard.'), nl
    ;   Choice == 2 -> write('Rules set to Advanced.'), nl
    ;   write('Invalid choice. Returning to main menu.'), nl
    ).


% --- BOARD INITIALIZATION ---

% Board Size Selection
:- dynamic(board_size/1).
board_size(5). % Default board size


% Initialize the board with 1 stone per square and place player pawns
initialize_board(Size, Board) :-
    length(Board, Size), % Create rows
    maplist(initialize_row(Size), Board).

initialize_row(Size, Row) :-
    length(Row, Size), % Create columns
    maplist(initialize_square, Row).

initialize_square(square(1, none)). % All squares start with 1 stone and no pawns

% Place player pawns on the board
place_pawns(Board, Size, UpdatedBoard) :-
    % Access the first and last rows
    nth1(1, Board, FirstRow), % First row
    nth1(Size, Board, LastRow), % Last row

    % Update the corners of the first row
    replace_nth(FirstRow, 1, square(1, player1), UpdatedFirstRow1), % Top-left
    replace_nth(UpdatedFirstRow1, Size, square(1, player2), UpdatedFirstRow), % Top-right

    % Update the corners of the last row
    replace_nth(LastRow, 1, square(1, player2), UpdatedLastRow1), % Bottom-left
    replace_nth(UpdatedLastRow1, Size, square(1, player1), UpdatedLastRow), % Bottom-right

    % Update the board with the modified rows
    replace_row(Board, 1, UpdatedFirstRow, TempBoard), % Replace the first row
    replace_row(TempBoard, Size, UpdatedLastRow, UpdatedBoard). % Replace the last row


% --- BOARD DRAWING ---

% Draw the board
draw_board(Board) :-
    length(Board, Size),
    draw_horizontal_border(Size),
    draw_rows(Board, Size, 1). % Start indexing at 1

% Draw the horizontal border
draw_horizontal_border(Size) :-
    write('+'),                                 % Start the horizontal border
    draw_repeated('--------+', Size),          % Ensure cell width matches the vertical cells
    nl.      

% Draw repeated characters
draw_repeated(_, 0).
draw_repeated(Char, Count) :-
    Count > 0,
    write(Char),
    NewCount is Count - 1,
    draw_repeated(Char, NewCount).

% Draw the rows
draw_rows([], _, _). % No rows left to draw
draw_rows([Row | Rest], Size, CurrentIndex) :-
    write('|'), % Start each row
    draw_cells(Row, CurrentIndex, NewIndex), % Draw the cells in the row, updating the index
    nl,
    draw_horizontal_border(Size), % Bottom border of the row
    draw_rows(Rest, Size, NewIndex). % Continue with the next row

% Draw the cells in a single row
draw_cells([], CurrentIndex, CurrentIndex). % No cells left to draw; index remains the same
draw_cells([square(Stones, Player) | Rest], CurrentIndex, NewIndex) :-
    format('~|~`0t~d~2+. ~w', [CurrentIndex, Stones]), % Write the index with leading zeroes and number of stones
    (   Player = none -> write('   |')  % No player on the square
    ;   Player = player1 -> write(' W |') % Player 1 pawn represented by 'A'
    ;   Player = player2 -> write(' B |') % Player 2 pawn represented by 'B'
    ),
    NextIndex is CurrentIndex + 1, % Increment the index
    draw_cells(Rest, NextIndex, NewIndex). % Process the next cell


% --- MOVE HANDLING ---

% move_pawn(+Board, +SourceIndex, +DestinationIndex, +Size, -UpdatedBoard)
move_pawn(Board, SourceIndex, DestinationIndex, Size, UpdatedBoard) :-
    % Convert indices to row/column coordinates
    index_to_coordinates(SourceIndex, Size, SourceRow, SourceCol),
    index_to_coordinates(DestinationIndex, Size, DestRow, DestCol),

    % Retrieve the source and destination squares
    nth1(SourceRow, Board, SourceRowList),
    nth1(SourceCol, SourceRowList, square(1, Pawn)), % Ensure the source has a pawn
    Pawn \= none,                                    % Ensure it’s not an empty square

    nth1(DestRow, Board, DestRowList),
    nth1(DestCol, DestRowList, square(1, none)),     % Ensure the destination is empty

    % Update the source and destination squares
    replace_nth(SourceRowList, SourceCol, square(1, none), UpdatedSourceRow),
    replace_row(Board, SourceRow, UpdatedSourceRow, TempBoard),

    replace_nth(DestRowList, DestCol, square(1, Pawn), UpdatedDestRow),
    replace_row(TempBoard, DestRow, UpdatedDestRow, UpdatedBoard).

% index_to_coordinates(+Index, +Size, -Row, -Col)
index_to_coordinates(Index, Size, Row, Col) :-
    Row is (Index - 1) // Size + 1,
    Col is (Index - 1) mod Size + 1.


% execute_move(+Board, +SourceIndex, +DestIndex, +Player, -UpdatedBoard)
execute_move(Board, SourceIndex, DestIndex, Player, UpdatedBoard) :-
    board_size(Size),
    index_to_coordinates(SourceIndex, Size, SourceRow, SourceCol),
    index_to_coordinates(DestIndex, Size, DestRow, DestCol),

    % Remove the pawn from the source square
    nth1(SourceRow, Board, SourceRowList),
    replace_nth(SourceRowList, SourceCol, square(1, none), UpdatedSourceRow),
    replace_row(Board, SourceRow, UpdatedSourceRow, TempBoard),

    % Place the pawn in the destination square
    nth1(DestRow, TempBoard, DestRowList),
    replace_nth(DestRowList, DestCol, square(1, Player), UpdatedDestRow),
    replace_row(TempBoard, DestRow, UpdatedDestRow, UpdatedBoard).


% --- GAME LOOP ---

% game_loop(+Board, +CurrentPlayer, +FirstMove)
game_loop(Board, CurrentPlayer, true) :- % First move
    player_name(CurrentPlayer, DisplayName), % Map internal name to user-friendly name
    format('~w turn.~n', [DisplayName]),
    write('Enter the index of the pawn to move (e.g., 05): '), nl,
    read(SourceIndex),
    write('Enter the index of the destination square (e.g., 09): '), nl,
    read(DestIndex),
    execute_move(Board, SourceIndex, DestIndex, CurrentPlayer, UpdatedBoard), % Perform the move
    draw_board(UpdatedBoard), % Display the updated board
    next_player(CurrentPlayer, NextPlayer), % Switch player
    game_loop(UpdatedBoard, NextPlayer, false). % Continue without the example text

game_loop(Board, CurrentPlayer, false) :- % Subsequent moves
    player_name(CurrentPlayer, DisplayName), % Map internal name to user-friendly name
    format('~w turn.~n', [DisplayName]),
    write('Enter the index of the pawn to move: '), nl,
    read(SourceIndex),
    write('Enter the index of the destination square: '), nl,
    read(DestIndex),
    execute_move(Board, SourceIndex, DestIndex, CurrentPlayer, UpdatedBoard), % Perform the move
    draw_board(UpdatedBoard), % Display the updated board
    next_player(CurrentPlayer, NextPlayer), % Switch player
    game_loop(UpdatedBoard, NextPlayer, false). % Continue without the example text

next_player(player1, player2).
next_player(player2, player1).


% --- UTILITY FUNCTIONS ---

% Utility to replace an element in a list
replace_nth([_|T], 1, Elem, [Elem|T]).
replace_nth([H|T], N, Elem, [H|R]) :-
    N > 1,
    N1 is N - 1,
    replace_nth(T, N1, Elem, R).

% Utility to replace a row in the board
replace_row([_|T], 1, Row, [Row|T]).
replace_row([H|T], N, Row, [H|R]) :-
    N > 1,
    N1 is N - 1,
    replace_row(T, N1, Row, R).

% player_name(+InternalName, -DisplayName)
player_name(player1, 'White').
player_name(player2, 'Black').