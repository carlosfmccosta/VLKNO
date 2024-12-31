:- use_module(library(lists)).
:- use_module(library(random)).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MENU AND GAME INITIALIZATION %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Main predicate to start the game
play :-
    display_menu.

% Displays the main menu options to the user.
display_menu :-
    nl,
    write('===== VLKNO Board Game ====='), nl,
    write('1. Human vs Human'), nl,
    write('2. Human vs Computer - (You are white)'), nl,
    write('3. Computer vs Human - (You are black)'), nl,
    write('4. Computer vs Computer'), nl,
    write('5. Exit'), nl,
    nl,
    write('Choose an option: '),
    read(Option),
    handle_option(Option).

% Handles the menu option selected by the user
handle_option(1) :-
    nl, write('Starting Human vs Human game...'), nl,
    ask_board_size(BoardSize),
    configure_game(human, human, BoardSize, none, none).
handle_option(2) :-
    nl, write('Starting Human vs Computer game...'), nl,
    ask_board_size(BoardSize),
    ask_ai_level(1, Level), % Prompt for AI level
    configure_game(human, computer, BoardSize, none, Level).
handle_option(3) :-
    nl, write('Starting Computer vs Human game...'), nl,
    ask_board_size(BoardSize),
    ask_ai_level(1, Level), % Prompt for AI level
    configure_game(computer, human, BoardSize, Level, none).
handle_option(4) :-
    nl, write('Starting Computer vs Computer game...'), nl,
    ask_board_size(BoardSize),
    ask_ai_level(1, Level1), % Prompt for AI level for Bot 1
    ask_ai_level(2, Level2), % Prompt for AI level for Bot 2
    configure_game(computer, computer, BoardSize, Level1, Level2).
handle_option(5) :-
    nl, write('Exiting the game. Goodbye!'), nl, !.
handle_option(_) :-
    nl, write('Invalid option. Please try again.'), nl,
    display_menu.

% Asks the user to choose the a board size
ask_board_size(BoardSize) :-
    nl, write('Select the board size:'), nl,
    write('1. 3x3'), nl,
    write('2. 5x5 (Default)'), nl,
    write('3. 7x7'), nl,
    write('Enter your choice (1-3): '),
    read(Choice),
    board_size_from_choice(Choice, BoardSize),
    nl, write('Selected board size: '), write(BoardSize), nl.

% Asks the user to choose the AI level
ask_ai_level(Bot, Level) :-
    nl, format('Select AI level for Bot ~w:', [Bot]), nl,
    write('1. Random Moves (Easy)'), nl,
    write('2. Greedy Evaluation (Medium)'), nl,
    write('Enter your choice (1-2): '),
    read(Choice),
    validate_ai_choice(Choice, Level).

validate_ai_choice(1, random) :- !. % If choice is 1, set level to random
validate_ai_choice(2, greedy) :- !. % If choice is 2, set level to greedy
validate_ai_choice(_, Level) :- % For any other input, handle invalid case
    nl, write('Invalid choice. Defaulting to Random Moves (Easy).'), nl,
    Level = random.

% Helper predicate to map choices to board sizes
board_size_from_choice(1, 3). % Choice 1 maps to 3x3
board_size_from_choice(3, 7). % Choice 3 maps to 7x7
board_size_from_choice(_, 5). % Any other input defaults to 5x5

% Configures the initial game state based on player types, board size, and AI levels.
configure_game(Player1Type, Player2Type, BoardSize, Level1, Level2) :-
    initial_state([player1(player(white, Player1Type, Level1)), 
                   player2(player(black, Player2Type, Level2)), 
                   board_size(BoardSize)], GameState),
    game_loop(GameState).

%%%%%%%%%%%%%%%%%%%%%%%%%
% GAME STATE MANAGEMENT %
%%%%%%%%%%%%%%%%%%%%%%%%%

% Initializes the game state with players, board, and turn.
initial_state(GameConfig, GameState) :-
    GameConfig = [player1(Player1), player2(Player2), board_size(BoardSize)],
    create_board(BoardSize, Board),
    place_pawns(Board, BoardSize, FinalBoard),
    GameState = [players([Player1, Player2]), board(FinalBoard), turn(Player2)]. % Start with Player2 (Black)

% Determines the next players turn.
next_player(Player1, [Player1, Player2], Player2). % If the current player is Player1, switch to Player2
next_player(Player2, [Player1, Player2], Player1). % If the current player is Player2, switch to Player1

%%%%%%%%%%%%%%%%%%%%%%%%
% BOARD INITIALIZATION %
%%%%%%%%%%%%%%%%%%%%%%%%

% Generates an empty board based on the board size.
create_board(BoardSize, Board) :-
    findall(Row, (between(1, BoardSize, _), create_row(BoardSize, Row)), Board).

%  Places pawns in the corners of the board.
place_pawns(Board, BoardSize, FinalBoard) :-
    nth1(BoardSize, Board, TopRow), % Top row (displayed last)
    nth1(1, Board, BottomRow), % Bottom row (displayed first)
    replace_cell(TopRow, 1, pawn(white, 1), NewTopRow1), % Top-left corner (White, now reversed to BottomLeft)
    replace_cell(NewTopRow1, BoardSize, pawn(black, 1), NewTopRowFinal), % Top-right corner (Black, now reversed to BottomRight)
    replace_cell(BottomRow, 1, pawn(black, 1), NewBottomRow1), % Bottom-left corner (Black, now reversed to TopLeft)
    replace_cell(NewBottomRow1, BoardSize, pawn(white, 1), NewBottomRowFinal), % Bottom-right corner (White, now reversed to TopRight)
    replace_rows(Board, BoardSize, NewTopRowFinal, TempBoard), % Replace top row
    replace_rows(TempBoard, 1, NewBottomRowFinal, FinalBoard). % Replace bottom row

% Creates a single row for the board
create_row(BoardSize, Row) :-
    length(Row, BoardSize),
    maplist(=(stone(1)), Row).

% Replaces a cell in a row by index
replace_cell(Row, Index, NewCell, NewRow) :-
    nth1(Index, Row, _, Rest),
    nth1(Index, NewRow, NewCell, Rest).

% Replaces a row in the board by index
replace_rows(Board, Index, NewRow, NewBoard) :-
    nth1(Index, Board, _, Rest),
    nth1(Index, NewBoard, NewRow, Rest).

%%%%%%%%%%%%%
% GAME LOOP %
%%%%%%%%%%%%%

% Main loop for managing game turns
game_loop(GameState) :-
    (game_over(GameState, Winner) ->
        % If the game is over, display the winner
        display_game(GameState),
        nl, write('Game over! The winner is: '), write(Winner), nl,
        display_menu
    ;
        % Extract current player and check their type
        GameState = [players([Player1, Player2]), board(_Board), turn(CurrentPlayer)],
        current_player_info(Player1, Player2, CurrentPlayer, PlayerColor, _Opponent),
        display_game(GameState),
        (   CurrentPlayer = player(_, human, _) ->
            write('It\'s '), write(PlayerColor), write('\'s turn (Human).'), nl,
            handle_input(GameState, PlayerColor, NewGameState)
        ;   CurrentPlayer = player(_, computer, Level) ->
            write('It\'s '), write(PlayerColor), write('\'s turn (Computer, Level '), write(Level), write(').'), nl,
            handle_ai_turn(GameState, Level, NewGameState)
        ),
        game_loop(NewGameState)
    ).

% Determines if the game is over and identifies the winner.
game_over(GameState, Winner) :-
    % Extract the current player and their color
    GameState = [players([Player1, Player2]), board(Board), turn(CurrentPlayer)],
    current_player_info(Player1, Player2, CurrentPlayer, Color, Opponent),

    % Find both pawns of the current player
    findall((R, C), pawn_at(Board, R, C, Color), [(R1, C1), (R2, C2)]),

    % Check if both pawns have no valid moves
    valid_moves_for_pawn(GameState, R1, C1, Moves1),
    valid_moves_for_pawn(GameState, R2, C2, Moves2),
    Moves1 = [], Moves2 = [],

    format('No valid moves found for ~w player.', [Color]), nl,

    % Declare the opponent as the winner
    Winner = Opponent.

% A helper function that determines the current player, their color, and identifies their opponent.
current_player_info(Player1, Player2, Player1, white, Player2). % Player1s info: white, opponent is Player2
current_player_info(Player1, Player2, Player2, black, Player1). % Player2s info: black, opponent is Player1

% Helper function that finds pawns at a specific location on the board
pawn_at(Board, Row, Col, Color) :-
    nth1(Row, Board, RowData),
    nth1(Col, RowData, pawn(Color, _)).

%%%%%%%%%%%%%%%%%%%%%%
% PLAYER INTERACTION %
%%%%%%%%%%%%%%%%%%%%%%

% Manages user input for selecting and moving pawns.
handle_input(GameState, Color, PlayerColor) :-
    write('Enter the index of the pawn you want to move: '), nl,
    read(SourceIndex),
    GameState = [players([_Player1, _Player2]), board(Board), turn(_CurrentPlayer)],
    length(Board, BoardSize), % Get the board size dynamically
    index_to_coordinates(SourceIndex, SR, SC, BoardSize),

    % Check if the selected pawn matches the players color
    nth1(SR, Board, Row),
    nth1(SC, Row, Cell),
    current_player_info(_Player1, _Player2, _CurrentPlayer, PlayerColor, _Opponent),
    (Cell = pawn(Color, _) -> % If the pawn belongs to the player
        valid_moves_for_pawn(GameState, SR, SC, ListOfMovesForPawn),
        (   ListOfMovesForPawn = [] ->
            write('No valid moves for this pawn. Try again.'), nl,
            handle_input(GameState, Color, PlayerColor) % Retry
        ;   findall(DestIndex,
                    (member(move(_, _, DR, DC, _), ListOfMovesForPawn),
                     coordinates_to_index(DR, DC, DestIndex, BoardSize)),
                    DestinationIndices),
            write('Valid Moves for Selected Pawn: '), write(DestinationIndices), nl,
            write('Enter the index of the destination: '), nl,
            read(DestinationIndex),
            index_to_coordinates(DestinationIndex, DR, DC, BoardSize),
            (   member(move(SR, SC, DR, DC, _), ListOfMovesForPawn) ->
                move(GameState, move(SR, SC, DR, DC, _), TempGameState),
                handle_stone_removal(TempGameState, SR, SC, NewGameState),
                handle_stone_placement(NewGameState, SR, SC, PlacedState),
                write('Turn complete. Switching players...'), nl,
                game_loop(PlacedState) % Continue
            ;   write('Invalid move. Try again.'), nl,
                handle_input(GameState, Color, PlayerColor) % Retry
            )
        )
    ;   write('Invalid pawn selection. You can only move your own pawns ('), write(PlayerColor), write(').'), nl,
        handle_input(GameState, Color, PlayerColor) % Retry
    ).

% Finds all valid moves for the current game state
valid_moves(GameState, ListOfMoves) :-
    GameState = [players([Player1, Player2]), board(Board), turn(CurrentPlayer)],
    current_player_info(Player1, Player2, CurrentPlayer, PlayerColor, _Opponent), % Get current players color
    length(Board, BoardSize),
    findall(
        move(SR, SC, DR, DC, Stones),
        (
            nth1(SR, Board, Row),
            nth1(SC, Row, Cell),
            Cell = pawn(PlayerColor, Stones), % Ensure the pawn matches the players color
            generate_destination(Board, SR, SC, DR, DC, BoardSize), % Generate possible destinations
            within_board_bounds(Board, DR, DC, BoardSize), % Ensure destination is within bounds
            nth1(DR, Board, DestRow),
            nth1(DC, DestRow, DestCell),
            \+ is_pawn(DestCell), % Exclude destinations occupied by pawns
            DestCell = stone(DestStones), % Ensure the destination is a stone
            DestStones \= 0, % Ensure the destination has stones
            abs(DestStones - Stones) =< 1 % Height difference must be -1, 0, or +1
        ),
        ListOfMoves
    ).

% Filters moves for a specific pawn
valid_moves_for_pawn(GameState, SR, SC, ListOfMovesForPawn) :-
    valid_moves(GameState, AllMoves),
    include(move_for_pawn(SR, SC), AllMoves, ListOfMovesForPawn).

% Executes a move and updates the game state.
move(GameState, move(SR, SC, DR, DC, _), NewGameState) :-
    GameState = [players([Player1, Player2]), board(Board), turn(CurrentPlayer)],
    
    % Retrieve the current pawn from the source cell
    nth1(SR, Board, SourceRow),
    nth1(SC, SourceRow, pawn(Color, Stones)),
    
    % Retrieve the existing stone count at the destination cell
    nth1(DR, Board, DestRow),
    nth1(DC, DestRow, stone(DestStones)),
    
    % Place the pawn in the destination cell, preserving the number of stones
    update_cell(Board, DR, DC, pawn(Color, DestStones), TempBoard1),
    
    % Remove the pawn from the source cell and revert it back to a stone with the same count
    update_cell(TempBoard1, SR, SC, stone(Stones), NewBoard),
    
    % Switch the turn
    next_player(CurrentPlayer, [Player1, Player2], NextPlayer),
    
    % Update the game state
    NewGameState = [players([Player1, Player2]), board(NewBoard), turn(NextPlayer)].

% Helper predicate to filter moves for a specific pawn by its source position
move_for_pawn(SR, SC, move(SR, SC, _, _, _)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% STACK AND STONE MANIPULATION %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Handles stone removal with shortest stacks and additional conditions
handle_stone_removal(GameState, PrevStackRow, PrevStackCol, NewGameState) :-
    GameState = [players([Player1, Player2]), board(Board), turn(CurrentPlayer)],
    length(Board, BoardSize),
    find_shortest_stacks(Board, BoardSize, PrevStackRow, PrevStackCol, ShortestStacks), % Get valid shortest stacks
    (   ShortestStacks = [] -> % If no valid stacks
        write('No valid stacks to remove stones from.'), nl,
        current_player_info(Player1, Player2, CurrentPlayer, _PlayerColor, Opponent),
        nl, write('Game over! The winner is: '), write(Opponent), nl,
        display_menu
    ;   write('Choose the index of the stack to remove a stone from (valid options: '),
        write(ShortestStacks), write('): '), nl,
        read(StackIndex),
        (   member(StackIndex, ShortestStacks) -> % Check if the users choice is valid
            index_to_coordinates(StackIndex, StackRow, StackCol, BoardSize),
            nth1(StackRow, Board, Row),
            nth1(StackCol, Row, Cell),
            Cell = stone(Count),
            NewCount is Count - 1,
            update_cell(Board, StackRow, StackCol, stone(NewCount), NewBoard),
            NewGameState = [players([Player1, Player2]), board(NewBoard), turn(CurrentPlayer)]
        ;   write('Invalid selection. Try again.'), nl,
            handle_stone_removal(GameState, PrevStackRow, PrevStackCol, NewGameState)
        )
    ).

% Finds the shortest stacks excluding 0-count stacks, occupied stacks, and the previous stack
find_shortest_stacks(Board, BoardSize, PrevRow, PrevCol, ShortestStacks) :-
    findall(
        Count-Index,
        (
            between(1, BoardSize, RowIndex),
            nth1(RowIndex, Board, Row),
            between(1, BoardSize, ColIndex),
            nth1(ColIndex, Row, Cell),
            Cell = stone(Count), % Only consider cells with stones
            Count > 0, % Exclude stacks with 0 stones
            coordinates_to_index(RowIndex, ColIndex, Index, BoardSize), % Get stack index
            \+ (RowIndex = PrevRow, ColIndex = PrevCol), % Exclude the previous stack
            \+ occupied_by_pawn(Board, RowIndex, ColIndex) % Ensure no pawn occupies the stack
        ),
        StacksWithCounts
    ),
    (   StacksWithCounts = [] -> % If no valid stacks
        ShortestStacks = [] % No valid stacks
    ;   % Find the minimum stack count
        maplist(arg(1), StacksWithCounts, Counts), % Extract counts
        custom_min_list(Counts, MinCount), % Find the minimum count
        % Get all stack indices with the minimum count
        findall(
            Index,
            member(MinCount-Index, StacksWithCounts),
            ShortestStacks
        )
    ).

% Finds the minimum value in a list
custom_min_list([H|T], Min) :-
    custom_min_list(T, H, Min).

% Base case: the list is empty, the current minimum is the result
custom_min_list([], Min, Min).

% Recursive case: choose the smaller value as the new minimum
custom_min_list([H|T], CurrentMin, Min) :-
    H < CurrentMin,
    custom_min_list(T, H, Min).
custom_min_list([H|T], CurrentMin, Min) :-
    H >= CurrentMin,
    custom_min_list(T, CurrentMin, Min).

% Handles placing stones on stacks.
handle_stone_placement(GameState, PrevStackRow, PrevStackCol, NewGameState) :-
    GameState = [players([Player1, Player2]), board(Board), turn(CurrentPlayer)],
    length(Board, BoardSize),
    findall(
        StackIndex,
        (
            between(1, BoardSize, RowIndex),
            nth1(RowIndex, Board, Row),
            between(1, BoardSize, ColIndex),
            nth1(ColIndex, Row, Cell),
            Cell = stone(Count), % Ensure the cell contains stones
            Count > 0, % Ensure the stack has at least 1 stone
            coordinates_to_index(RowIndex, ColIndex, StackIndex, BoardSize),
            \+ (RowIndex = PrevStackRow, ColIndex = PrevStackCol), % Exclude the source stack
            \+ occupied_by_pawn(Board, RowIndex, ColIndex) % Ensure the stack is unoccupied
        ),
        ValidStacks
    ),
    current_player_info(Player1, Player2, CurrentPlayer, _PlayerColor, _Opponent),
    (   ValidStacks = [] -> % No valid stacks to place stones
        write('No valid stacks to place stones.'), nl,
        write('Game over! The winner is: '), write(CurrentPlayer), nl,
        display_menu % Return to the menu after the game ends
    ;   % If valid stacks are available, proceed as usual
        write('Choose the index of the stack to place a stone on (valid options: '),
        write(ValidStacks), write('): '), nl,
        read(StackIndex),
        index_to_coordinates(StackIndex, StackRow, StackCol, BoardSize),
        (   % Ensure the chosen stack is valid and not the source stack
            member(StackIndex, ValidStacks) ->
            nth1(StackRow, Board, Row),
            nth1(StackCol, Row, Cell),
            Cell = stone(Count), % Ensure the cell contains stones
            NewCount is Count + 1,
            update_cell(Board, StackRow, StackCol, stone(NewCount), NewBoard),
            NewGameState = [players([Player1, Player2]), board(NewBoard), turn(CurrentPlayer)],
            write('Stone placed successfully!'), nl
        ;   write('Invalid selection. Try again.'), nl,
            handle_stone_placement(GameState, PrevStackRow, PrevStackCol, NewGameState)
        )
    ).


% Helper function that checks if a specific cell on the board is occupied by any pawn.
occupied_by_pawn(Board, RowIndex, ColIndex) :-
    nth1(RowIndex, Board, Row),
    nth1(ColIndex, Row, Cell),
    Cell = pawn(_, _). % True if the cell contains a pawn.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% STACK AND STONE MANIPULATION AI %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Handles the AIs turn
handle_ai_turn(GameState, Level, NewGameState) :-
    GameState = [_, board(Board), turn(_CurrentPlayer)],
    write('Do you want the AI to proceed with its move? (y/n): '),    
    read(Confirmation),
    (   Confirmation = y ->
        % Step 1: Select and perform a move
        choose_move(GameState, Level, Move),
        Move = move(SR, SC, DR, DC, _), % Extract move details
        length(Board, BoardSize),
        coordinates_to_index(SR, SC, SourceIndex, BoardSize),
        coordinates_to_index(DR, DC, DestinationIndex, BoardSize),
        write('The computer moved its pawn from index '), write(SourceIndex),
        write(' to index '), write(DestinationIndex), write('.'), nl,
        move(GameState, Move, TempGameState),

        % Step 2: AI removes a stone
        handle_stone_removal_ai(TempGameState, SR, SC, TempGameState2),

        % Step 3: AI places a stone
        handle_stone_placement_ai(TempGameState2, SR, SC, NewGameState)
    ;   write('AI move canceled. Returning to the main menu.'), nl,
        display_menu, % Return to the menu
        fail % Stop the game loop
    ).

choose_move(GameState, random, Move) :-
    valid_moves(GameState, Moves), % Get all valid moves
    (   Moves = [] -> % No valid moves
        write('No valid moves available for AI.'), nl, fail
    ;   random_member(Move, Moves) % Choose a random move
    ).

% Handles stone removal for the AI
handle_stone_removal_ai(GameState, PrevStackRow, PrevStackCol, NewGameState) :-
    GameState = [players([Player1, Player2]), board(Board), turn(CurrentPlayer)],
    length(Board, BoardSize),
    find_shortest_stacks(Board, BoardSize, PrevStackRow, PrevStackCol, ShortestStacks),
    current_player_info(Player1, Player2, CurrentPlayer, PlayerColor, Opponent),
    (   ShortestStacks = [] -> % No valid stacks for stone removal
        display_game(GameState),
        format('No valid stacks for the AI (~w) to remove stones from.', [PlayerColor]), nl,
        % Check if the opponent can make a valid move
        next_player(CurrentPlayer, [Player1, Player2], NextPlayer),
        GameStateUpdated = [players([Player1, Player2]), board(Board), turn(NextPlayer)],
        (   valid_moves(GameStateUpdated, OpponentMoves), OpponentMoves \= [] ->
            % Opponent can make moves, so just switch turns
            NewGameState = GameStateUpdated
        ;   % Neither player can proceed; declare the winner
            write('Game over! The winner is: '), write(Opponent), nl,
            display_menu,
            fail
        )
    ;   % Valid stacks exist; proceed with stone removal
        random_member(StackIndex, ShortestStacks),
        index_to_coordinates(StackIndex, StackRow, StackCol, BoardSize),
        nth1(StackRow, Board, Row),
        nth1(StackCol, Row, Cell),
        Cell = stone(Count),
        NewCount is Count - 1,
        update_cell(Board, StackRow, StackCol, stone(NewCount), NewBoard),
        NewGameState = [players([Player1, Player2]), board(NewBoard), turn(CurrentPlayer)],
        write('The computer removed a stone from stack index '), write(StackIndex), write('.'), nl
    ).


% Handles stone placement for the AI
handle_stone_placement_ai(GameState, PrevStackRow, PrevStackCol, NewGameState) :-
    GameState = [players([Player1, Player2]), board(Board), turn(CurrentPlayer)],
    length(Board, BoardSize),
    findall(
        StackIndex,
        (
            between(1, BoardSize, RowIndex),
            nth1(RowIndex, Board, Row),
            between(1, BoardSize, ColIndex),
            nth1(ColIndex, Row, Cell),
            Cell = stone(Count), % Ensure the cell contains stones
            Count > 0, % Ensure the stack has at least 1 stone
            coordinates_to_index(RowIndex, ColIndex, StackIndex, BoardSize),
            \+ (RowIndex = PrevStackRow, ColIndex = PrevStackCol), % Exclude the source stack
            \+ occupied_by_pawn(Board, RowIndex, ColIndex) % Ensure the stack is unoccupied
        ),
        ValidStacks
    ),
    current_player_info(Player1, Player2, CurrentPlayer, PlayerColor, Opponent),
    (   ValidStacks = [] -> % No valid stacks to place stones
        display_game(GameState),
        format('No valid stacks for the AI (~w) to place stones.', [PlayerColor]), nl,
        write('Game over! The winner is: '), write(Opponent), nl, % Correctly declare the opponent as the winner
        display_menu
    ;   random_member(StackIndex, ValidStacks), % Randomly choose a valid stack
        index_to_coordinates(StackIndex, StackRow, StackCol, BoardSize),
        write('The computer is placing a stone on index '), write(StackIndex), write('.'), nl,
        nth1(StackRow, Board, Row),
        nth1(StackCol, Row, Cell),
        Cell = stone(Count),
        NewCount is Count + 1,
        update_cell(Board, StackRow, StackCol, stone(NewCount), NewBoard),
        NewGameState = [players([Player1, Player2]), board(NewBoard), turn(CurrentPlayer)]
    ).


%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MOVEMENT AND VALIDATION %
%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Generates potential destinations for a pawn.

% Generates orthogonal moves
generate_destination(_Board, SR, SC, DR, SC, BoardSize) :-
    DR is SR + 1,
    within_board_bounds(_, DR, SC, BoardSize). % Move down

generate_destination(_Board, SR, SC, DR, SC, BoardSize) :-
    DR is SR - 1,
    within_board_bounds(_, DR, SC, BoardSize). % Move up

generate_destination(_Board, SR, SC, SR, DC, BoardSize) :-
    DC is SC + 1,
    within_board_bounds(_, SR, DC, BoardSize). % Move right

generate_destination(_Board, SR, SC, SR, DC, BoardSize) :-
    DC is SC - 1,
    within_board_bounds(_, SR, DC, BoardSize). % Move left

% Generates diagonal moves
generate_destination(_Board, SR, SC, DR, DC, BoardSize) :-
    DR is SR + 1,
    DC is SC + 1,
    within_board_bounds(_, DR, DC, BoardSize). % Down-right

generate_destination(_Board, SR, SC, DR, DC, BoardSize) :-
    DR is SR + 1,
    DC is SC - 1,
    within_board_bounds(_, DR, DC, BoardSize). % Down-left

generate_destination(_Board, SR, SC, DR, DC, BoardSize) :-
    DR is SR - 1,
    DC is SC + 1,
    within_board_bounds(_, DR, DC, BoardSize). % Up-right

generate_destination(_Board, SR, SC, DR, DC, BoardSize) :-
    DR is SR - 1,
    DC is SC - 1,
    within_board_bounds(_, DR, DC, BoardSize). % Up-left

% Helper predicate to check if a cell is occupied by a pawn
is_pawn(pawn(_, _)).

% Checks if the row and column are within the bounds of the board
within_board_bounds(_Board, Row, Col, BoardSize) :-
    nonvar(Row), nonvar(Col), % Ensure Row and Col are instantiated
    Row > 0, Row =< BoardSize, % Ensure Row is within bounds
    Col > 0, Col =< BoardSize. % Ensure Col is within bounds

%%%%%%%%%%%%%%%%%%%%%
% DISPLAY FUNCTIONS %
%%%%%%%%%%%%%%%%%%%%%

% Displays the current game state, including the board
display_game(GameState) :-
    GameState = [players(_Players), board(Board), _Turn],
    nl, write('===== VLKNO Board ====='), nl,
    nl,
    display_board(Board).

% Displays the board row by row
display_board(Board) :-
    length(Board, BoardSize),
    write('+'), draw_delimiters(BoardSize), % Top delimiter
    reverse(Board, ReversedBoard), % Reverse the order of rows
    display_rows(ReversedBoard, BoardSize, BoardSize).

% Recursively displays each row
display_rows([], _, _) :- true. % Do nothing for an empty list
display_rows([Row], RowNum, BoardSize) :- % Handle the last row separately
    write('|'), display_row(Row, RowNum, BoardSize, 1), % Display the last row
    nl, write('+'), draw_delimiters(BoardSize). % Final bottom delimiter
display_rows([Row | Rows], RowNum, BoardSize) :-
    write('|'), display_row(Row, RowNum, BoardSize, 1), % Display the row
    nl, write('+'), draw_delimiters(BoardSize), % Add row delimiter
    NextRowNum is RowNum - 1,
    display_rows(Rows, NextRowNum, BoardSize).

% Draws horizontal delimiters between rows.
% Base case: when N is 0, end the line
draw_delimiters(0) :-
    nl.

% Recursive case: draw one delimiter and continue
draw_delimiters(N) :-
    N > 0,
    write('----------+'),
    N1 is N - 1,
    draw_delimiters(N1).

% Displays a single row
display_row([], _, _, _) :- true. % No extra `|` at the end of the row
display_row([Cell | Cells], RowNum, BoardSize, ColNum) :-
    Index is (RowNum - 1) * BoardSize + ColNum,
    format_cell(Cell, Index), % Display the cell content
    write('|'), % End each cell with a vertical line
    NextColNum is ColNum + 1,
    display_row(Cells, RowNum, BoardSize, NextColNum).

% Formats individual cells for display

% Format a cell containing a pawn
format_cell(pawn(white, Count), Index) :-
    format(' ~|~`0t~d~2+.  ~d  W', [Index, Count]). % White pawn
format_cell(pawn(black, Count), Index) :-
    format(' ~|~`0t~d~2+.  ~d  B', [Index, Count]). % Black pawn

% Format a cell containing a stone
format_cell(stone(Count), Index) :-
    format(' ~|~`0t~d~2+.  ~d   ', [Index, Count]).

% Format an empty cell
format_cell(empty, Index) :-
    format(' ~|~`0t~d~2+.     ', [Index]).

% Handle unknown cell types
format_cell(_, _) :-
    write('   ?   '). % Default for unknown cells

%%%%%%%%%%%%%
% UTILITIES %
%%%%%%%%%%%%%

% Manually define between/3
between(Low, High, Low) :- Low =< High.
between(Low, High, Value) :-
    Low < High,
    Next is Low + 1,
    between(Next, High, Value).

% Converts a single index to row and column coordinates
index_to_coordinates(Index, Row, Col, BoardSize) :-
    integer(Index), % Ensure the input is an integer
    Row is (Index - 1) // BoardSize + 1,
    Col is (Index - 1) mod BoardSize + 1.

% Converts row and column coordinates to an index
coordinates_to_index(Row, Col, Index, BoardSize) :-
    integer(Row), % Ensure the input is an integer
    integer(Col), % Ensure the input is an integer
    Index is (Row - 1) * BoardSize + Col.

% Update a specific cell in the board
update_cell(Board, Row, Col, NewValue, NewBoard) :-
    nth1(Row, Board, OldRow),
    replace_cell(OldRow, Col, NewValue, NewRow),
    replace_row(Board, Row, NewRow, NewBoard).

% Replace a specific row in the board
replace_row(Board, Row, NewRow, NewBoard) :-
    nth1(Row, Board, _, Rest), % Remove the old row
    nth1(Row, NewBoard, NewRow, Rest). % Insert the new row
