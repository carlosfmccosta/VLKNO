:- use_module(library(lists)).

% --- GAME IMPLEMENTATION ---

% play/0: Main predicate to start the game
play :-
    display_menu.

% display_menu/0: Displays the main menu
display_menu :-
    write('Welcome to VLKNO!'), nl,
    write('1. Start Game'), nl,
    write('2. Select Board Size'), nl,
    write('3. Set Rules'), nl,
    write('4. Exit'), nl,
    read(Choice), 
    handle_menu_choice(Choice).

% handle_menu_choice/1: Handles the menu selection
handle_menu_choice(1) :-
    board_size(Size),
    initial_state(Size, GameState),
    game_loop(GameState).
handle_menu_choice(2) :- 
    select_board_size,
    display_menu.
handle_menu_choice(3) :- 
    set_rules,
    display_menu.
handle_menu_choice(4) :- 
    write('Thank you for playing VLKNO!'), nl.

% select_board_size/0: Allows the user to set the board size
select_board_size :-
    write('Select the board size:'), nl,
    write('1. Small (3x3)'), nl,
    write('2. Medium (5x5)'), nl,
    write('3. Large (7x7)'), nl,
    read(Choice),
    (   Choice == 1 -> retractall(board_size(_)), assert(board_size(3)), write('Board size set to Small (3x3).'), nl
    ;   Choice == 2 -> retractall(board_size(_)), assert(board_size(5)), write('Board size set to Medium (5x5).'), nl
    ;   Choice == 3 -> retractall(board_size(_)), assert(board_size(7)), write('Board size set to Large (7x7).'), nl
    ;   write('Invalid choice. Returning to main menu.'), nl
    ).

% set_rules/0: Allows the user to set the game rules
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

:- dynamic(board_size/1).
board_size(5). % Default board size

% initial_state/2: Sets up the initial game state
initial_state(Size, game_state(Board, white, [white, black])) :-
    initialize_board(Size, Board).

% initialize_board/2: Creates an empty board of the specified size
initialize_board(Size, Board) :-
    % Create board structure
    length(Board, Size),
    maplist(make_row(Size), Board),  % Initialize each row
    
    % Initialize all squares
    maplist(maplist(initialize_square), Board),
    
    % Now we have a valid board with all squares initialized
    write('Board before placing pieces: '), nl,
    write(Board), nl,
    
    % Try to place initial pieces
    place_initial_pieces(Board, Size).


% make_row/2: Creates a row of the specified size filled with empty squares
make_row(Size, Row) :-
    length(Row, Size),  % Ensure the row has the correct size
    maplist(initialize_square, Row).  % Initialize each square


initialize_row(Size, Row) :-
    write('Initializing row...'), nl,
    (   length(Row, Size)
    ->  write('Row length set.'), nl
    ;   write('Failed to set row length.'), nl, fail
    ),
    (   maplist(initialize_square, Row)
    ->  write('Squares initialized.'), nl
    ;   write('Failed to initialize squares.'), nl, fail
    ).

initialize_square(square(1, none)). % All squares start with 1 stone and no pawns

% place_initial_pieces/2: Places the starting pieces on the board
place_initial_pieces(Board, Size) :-
    % Get first and last row
    nth1(1, Board, FirstRow),
    write('First row: '), write(FirstRow), nl,
    
    nth1(Size, Board, LastRow),
    write('Last row: '), write(LastRow), nl,
    
    % Update corners of first row
    replace_nth(FirstRow, 1, square(1, white), UpdatedFirstRow1),
    write('After placing white in top-left: '), write(UpdatedFirstRow1), nl,
    
    replace_nth(UpdatedFirstRow1, Size, square(1, black), UpdatedFirstRow),
    write('After placing black in top-right: '), write(UpdatedFirstRow), nl,
    
    % Replace first row in board
    replace_row(Board, 1, UpdatedFirstRow, TempBoard1),
    write('After replacing first row: '), write(TempBoard1), nl.
% --- GAME LOGIC ---

% game_loop/1: Main game loop
game_loop(GameState) :-
    display_game(GameState),
    (   game_over(GameState, Winner)
    ->  format('Game Over! Winner: ~w~n', [Winner])
    ;   GameState = game_state(_, CurrentPlayer, _),
        (   CurrentPlayer = white
        ->  write('White player, enter your move (SourceIndex-DestinationIndex):'), nl,
            read(Move)
        ;   write('Black player, enter your move (SourceIndex-DestinationIndex):'), nl,
            read(Move)
        ),
        move(GameState, Move, NewGameState),
        game_loop(NewGameState)
    ).

% display_game/1: Displays the current board state
display_game(game_state(Board, CurrentPlayer, _)) :-
    write('Current Board:'), nl,
    draw_board(Board),
    format('Next Player: ~w~n', [CurrentPlayer]).

% --- BOARD DRAWING ---
% Draw the board
draw_board(Board) :-
    length(Board, Size),
    draw_horizontal_border(Size),
    draw_rows(Board, 1). % Start numbering squares from 1

% Draw the horizontal border
draw_horizontal_border(Size) :-
    write('+'),
    draw_border_segments(Size),
    nl.

% Draw each segment of the border
draw_border_segments(0). % Base case: no more segments
draw_border_segments(Size) :-
    Size > 0,
    write('--------+'), % Adjust border length for new cell format
    NewSize is Size - 1,
    draw_border_segments(NewSize).

% Draw all rows
draw_rows([], _). % No rows left to draw
draw_rows([Row | Rest], StartIndex) :-
    length(Row, RowLength), % Get the number of squares in the current row
    draw_row(Row, StartIndex), % Draw the row
    draw_horizontal_border(RowLength), % Draw the horizontal border after the row
    NextIndex is StartIndex + RowLength, % Update the index for the next row
    draw_rows(Rest, NextIndex). % Continue with the rest of the board

% Draw a single row
draw_row(Row, StartIndex) :-
    write('|'),
    assign_numbers(Row, StartIndex, NumberedRow), % Assign square numbers to the row
    maplist(draw_cell, NumberedRow), % Draw each cell with its number and piece
    nl.

% Assign square numbers to each cell in the row
assign_numbers([], _, []). % Base case: no more cells
assign_numbers([Square | Rest], CurrentIndex, [(Square, CurrentIndex) | NumberedRest]) :-
    NextIndex is CurrentIndex + 1, % Increment the index for the next square
    assign_numbers(Rest, NextIndex, NumberedRest). % Continue with the rest

% Draw a single cell with square number and piece
draw_cell((square(_, none), Index)) :-
    format('~2d. ~s    |', [Index, ' ']). % Empty square (display a space or "empty")

draw_cell((square(_, white), Index)) :-
    format('~2d. W  |', [Index]). % White piece

draw_cell((square(_, black), Index)) :-
    format('~2d. B  |', [Index]). % Black piece


% Draw the horizontal border
draw_horizontal_border(Size) :- 
    write('+--------'), 
    draw_border_segments(Size), 
    nl.

% Draw each segment of the border
draw_border_segments(0). % Base case: no more segments
draw_border_segments(Size) :- 
    Size > 0, 
    write('--------'), 
    NewSize is Size - 1, 
    draw_border_segments(NewSize).











% move/3: Executes a move if valid
move(game_state(Board, Player, Players), [SourceRow, SourceCol, DestRow, DestCol], game_state(NewBoard, NextPlayer, Players)) :-
    nth1(SourceRow, Board, SourceRowList),
    nth1(SourceCol, SourceRowList, square(SourceStones, Player)),
    nth1(DestRow, Board, DestRowList),
    nth1(DestCol, DestRowList, square(DestStones, none)),
    abs(SourceStones - DestStones) =< 1,
    replace_nth(SourceRowList, SourceCol, square(SourceStones, none), UpdatedSourceRow),
    replace_row(Board, SourceRow, UpdatedSourceRow, TempBoard),
    replace_nth(DestRowList, DestCol, square(DestStones, Player), UpdatedDestRow),
    replace_row(TempBoard, DestRow, UpdatedDestRow, NewBoard),
    next_player(Player, Players, NextPlayer).

% valid_moves/2: Lists all valid moves
valid_moves(game_state(Board, Player, _), Moves) :-
    findall([SourceRow, SourceCol, DestRow, DestCol], valid_move(Board, Player, SourceRow, SourceCol, DestRow, DestCol), Moves).

valid_move(Board, Player, SourceRow, SourceCol, DestRow, DestCol) :-
    nth1(SourceRow, Board, SourceRowList),
    nth1(SourceCol, SourceRowList, square(SourceStones, Player)),
    nth1(DestRow, Board, DestRowList),
    nth1(DestCol, DestRowList, square(DestStones, none)),
    abs(SourceStones - DestStones) =< 1,
    valid_move_distance(SourceRow, SourceCol, DestRow, DestCol).

% game_over/2: Checks if the game is over and determines the winner
game_over(game_state(Board, _, _), Winner) :-
    \+ valid_moves(game_state(Board, white, _), _),
    Winner = black.
game_over(game_state(Board, _, _), Winner) :-
    \+ valid_moves(game_state(Board, black, _), _),
    Winner = white.

% choose_move/3: AI selects a move
choose_move(game_state(Board, Player, _), 1, Move) :-
    valid_moves(game_state(Board, Player, _), Moves),
    random_member(Move, Moves).

% next_player/3: Alternates between players
next_player(white, [white, black], black).
next_player(black, [white, black], white).

% replace_row/4: Replaces a row in the board
replace_row([_|T], 1, Row, [Row|T]).
replace_row([H|T], N, Row, [H|R]) :-
    N > 1,
    N1 is N - 1,
    replace_row(T, N1, Row, R).

% replace_nth/4: Replaces an element in a list
replace_nth([_|T], 1, Elem, [Elem|T]).
replace_nth([H|T], N, Elem, [H|R]) :-
    N > 1,
    N1 is N - 1,
    replace_nth(T, N1, Elem, R).

% valid_move_distance/4: Checks if a move is within one space
valid_move_distance(SourceRow, SourceCol, DestRow, DestCol) :-
    RowDiff is abs(DestRow - SourceRow),
    ColDiff is abs(DestCol - SourceCol),
    RowDiff =< 1, ColDiff =< 1.
