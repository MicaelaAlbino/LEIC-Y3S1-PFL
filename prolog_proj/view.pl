%view
:-use_module(library(lists)).

/*
display MAIN menu
*/

display_main_menu:-
    write('Welcome the Turtle game!'),nl,
    write('You can choose your game configurations by typing the numbers related to each menu selector'),nl,
    write('1 Start'), nl,
    write('2 Exit'),nl.

/*
display PLAYER TYPE menu
*/

display_player_type_menu:-
    write('Player type menu'),nl,
    write('Choose the type of players'),nl,
    write('1 Play against a bot '),nl,
    write('2 Computer plays against itself'),nl,
    write('3 Two players'),nl,
    write('4 Exit'),nl.

/*
display BOT DIFFICULTY menu
*/

display_difficulty_menu:-
    write('Difficulty menu'),nl,
    write('Choose the difficulty level'),nl,
    write('1 Low difficulty - bot chooses random movements'),nl,
    write('2 High difficulty - bot chooses the best play from the movements availabe'),nl,
    write('3 Exit'),nl.

display_bot_difficulty_menu:-
    write('Bot Difficulty menu'),nl,
    write('Choose the difficulty level'),nl,
    write('1 Low difficulty - bot chooses random movements'),nl,
    write('2 High difficulty - bot chooses the best play from the movements availabe'),nl,
    write('3 Exit'),nl.

/*
display GAME STATE
    `display_board` predicate is used to show the `Board`.
    `display_scores` predicate is used to show the scored pieces for both players.
    `display_player_turn` predicate is used to display the player that has to make a move.

*/

display_game(GameState):-
    [Board, Player, _] = GameState,
    display_board(Board),
    display_scores(GameState),
    display_player_turn(Player).

% display_board(+Board) - display the game board, using other display predicates
display_board(Board) :-
    nl,
    write('Game Board:'), nl,
    nth1(1, Board, FirstRow), 
    length(FirstRow, NumCols),
    display_column_headers(NumCols),
    display_rows(Board, 1).

% display_column_headers(+NumCols) - display the header of each column of the board
display_column_headers(NumCols) :-
    write('Columns'), 
    display_column(1, NumCols).

display_column(NumCols, NumCols):- format('|       Col ~d       |', [NumCols]),nl.
display_column(ColNum, NumCols):- ColNum < NumCols,
    format('|       Col ~d       |', [ColNum]),
    NextColNum is ColNum + 1,
    display_column(NextColNum, NumCols).


display_rows([], _).

% display_rows(+Rows, +RowNumber) display the rows of the board
display_rows([Row | Rest], RowNumber):-
    write('-------------------------------------------------------------------------------------------'),nl,
    format('Row ~d: ', [RowNumber]),
    nl,
    reverse_row_cells(Row,[],RevRow),
    get_row_cells(RevRow, [], LastElements, [],RemainingCells),
    write('       '),
    display_cells(LastElements),
    get_row_cells(RemainingCells, [], LastElements1, [],RemainingCells1),
    write('       '),
    display_cells(LastElements1),
    get_row_cells(RemainingCells1, [], LastElements2, [], RemainingCells2),
    write('       '),
    display_cells(LastElements2),
    get_row_cells(RemainingCells2, [], LastElements3,[], RemainingCells3),
    write('       '),
    display_cells(LastElements3),
    get_row_cells(RemainingCells3, [], LastElements4, [], _RemainingCells4),
    write('       '),
    display_cells(LastElements4),
    NextRow is RowNumber + 1,
    display_rows(Rest, NextRow).


% reverse_row_cells(+Row, +RevRow ,-Res) Reverse the cells in the Row
reverse_row_cells([], RevRow, RevRow).

reverse_row_cells([[] | Rest],RevRow, Res):-
    append(RevRow, [[]], NewRevRow),
    reverse_row_cells(Rest, NewRevRow, Res).

reverse_row_cells([Cell | Rest],RevRow, Res):-
    reverse(Cell, RevCell),
    append(RevRow, [RevCell], NewRevRow),
    reverse_row_cells(Rest, NewRevRow, Res).

% get_row_cells(+Row, +LastElements, -ResLastElements, +RemainingCells, -ResRemainingCells) Takes a row and extracts the cells in the row
% if there is no piece in a slot, the 0-0 piece is used but is not displayed
get_row_cells([], LastElements, LastElements, RemainingCells, RemainingCells).

get_row_cells([[]| Rest], LastElements, ResLastElements, RemainingCells, ResRemainingCells):-
    append(LastElements, [0-0], NewLastElements),
    append(RemainingCells, [[]], NewRemainingCells),
    get_row_cells(Rest, NewLastElements, ResLastElements, NewRemainingCells, ResRemainingCells).

get_row_cells([Cell | Rest], LastElements, ResLastElements, RemainingCells, ResRemainingCells):- Cell \= [],
    [H | T] = Cell,
    append(LastElements, [H], NewLastElements),
    append(RemainingCells, [T], NewRemainingCells),
    get_row_cells(Rest, NewLastElements, ResLastElements, NewRemainingCells, ResRemainingCells).

% display_cells(+CellList) - display a cell, a cell is a slot of the board

display_cells([]):- nl.
display_cells([H | T]):-
    write('|'),
    display_single_piece(H),
    write('|'),
    display_cells(T).

% display_padding(+Padding) - write ' ' characteres with the size of Padding
display_padding(Padding) :-
    Padding > 0,            
    write(' '),              
    NewPadding is Padding - 1, 
    display_padding(NewPadding). 

display_padding(0). % Base case: Stop when Padding reaches 0.

display_single_piece(0-0):-
    Padding is 8 ,
    display_padding(Padding),
    write('   '),
    display_padding(Padding).

% display_single_piece(+Piece) - display a piece
display_single_piece(Piece):-
    Padding is 8 ,
    display_padding(Padding),
    write(Piece),
    display_padding(Padding).

% display_player_turn(+Player) - display the user´s turn
display_player_turn([Id | _T]):-
    format('Player ~d, its your turn!', [Id]),
    nl.

% display_player_move_piece_choice_menu - display the menu to input the piece the user wants to move
display_player_move_piece_choice_menu:-
    write('Give the number of the turtle you want to move!'),nl,
    write('Turtle: ').
    
% display_player_move_position_choice_menu(+Move,+Acc) display the moves available

display_player_move_position_choice_menu([], _Acc).
display_player_move_position_choice_menu([H | T], Acc):-
    Action-Col-Row = H,  % Deconstruct the term
    format('~d | Move: ~w (Col: ~w, Row: ~w)', [Acc,Action, Col, Row]), nl, 
    NewAcc is Acc + 1,
    display_player_move_position_choice_menu(T, NewAcc).
    
% display_scores(+GameState) Using the GameState, display the pieces score by each of the players
% there are 2 predicates because the players are swapped in each move, so there is a case where Player1 is the current player and when
% player 1 is the next player
display_scores(GameState):-
    [_,P1, P2] = GameState,
    [Id1 | _T1] = P1,
    [_Id2 | _T2] = P2,
    last(P1, ScoreP1),
    last(P2, ScoreP2), nl,
    Id1 =:= 1,
    format('Player 1 score: ~w', [ScoreP1]), nl,
    format('Player 2 score: ~w', [ScoreP2]), nl.

display_scores(GameState):-
    [_,P1, P2] = GameState,
    [Id1 | _T1] = P1,
    [_Id2 | _T2] = P2,
    last(P1, ScoreP1),
    last(P2, ScoreP2), nl,
    Id1 =:= 2,
    format('Player 1 score: ~w', [ScoreP2]), nl,
    format('Player 2 score: ~w', [ScoreP1]), nl.

% display_winner(+Winner) Receives 'Draw' or a Winner (1 or 2) and displays the end og the game
display_winner('Draw'):-
nl,
    write('**************************************************'), nl,
    write('*                                                *'), nl,
    write('*                 IT`S A DRAW                    *'), nl,
    write('*                                                *'), nl,
    write('**************************************************'), nl,!.

display_winner(Id):-
nl,
    write('**************************************************'), nl,
    write('*                                                *'), nl,
    format('*           WINNER IS : PLAYER ~w                 *', [Id]), nl,
    write('*                                                *'), nl,
    write('**************************************************'), nl,!.
