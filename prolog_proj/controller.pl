% controller

:-use_module(library(lists)).
:- use_module(library(between)).

:- consult(view).

/*
Main Menu controller
*/

main_menu_controller(ConfigurationList):-
    display_main_menu,
    get_char(Input),
    skip_line,  
    validate_choice_main_menu(Input,_Choice, ConfigurationList).

    % player chooses START
main_menu_controller(1, ChoiceList):-
   player_type_menu_controller(ChoiceList ).


/*
Player Type Menu controller
*/

player_type_menu_controller(ChoiceList):-
    display_player_type_menu,
    get_char(Input),
    skip_line,  
    validate_choice_player_type_menu(Input,ChoiceList).

    % player chooses Human Computer
player_type_menu_controller(1, ChoiceList):-
    difficulty_menu_controller(Choice),
    ChoiceList = [1, Choice].

    % player chooses Computer Computer
player_type_menu_controller(2, ChoiceList):-
    nl,write('Bot1!'), nl,
    bot_difficulty_menu_controller(Choice1),
    write('Bot2!'), nl,
    bot_difficulty_menu_controller(Choice2),
    ChoiceList = [2, Choice1, Choice2].

    % player chooses Human Human
player_type_menu_controller(3, ChoiceList):-
    write('H H Game!'), nl,
    ChoiceList = [3].


/*
Difficulty Level Menu controller
*/

difficulty_menu_controller(Choice):-
    display_difficulty_menu,
    get_char(Input),
    skip_line,  
    validate_choice_dif_menu(Input,Choice).

/*
2 Bots Difficulty Level Menu controller
*/

bot_difficulty_menu_controller(Choice):-
    display_bot_difficulty_menu,
    get_char(Input),
    skip_line,
    % nl,write(Input),nl,
    validate_choice_bot_dif_menu(Input,Choice).


/*
Next Move Menu controller for human player
*/

player_move_controller(GameState, Move):-
    [Board, Player, _] = GameState,
    [Id, _, PiecesScored] = Player,
    player_move_piece_choice_controller(Id,PieceNumb, PiecesScored),
    get_possible_piece_positions(Id,Board, Id-PieceNumb, Positions, RowO, ColO),
    player_move_position_choice_controller(Positions,_-ColF-RowF),
    Move = Id-PieceNumb-RowO-RowF-ColO-ColF.

player_move_piece_choice_controller(Id,Piece, PiecesScored):-
    display_player_move_piece_choice_menu,
    get_char(Input),
    skip_line,
    char_code(Input, _InputCode),
    validate_piece_choice_menu(Id, Input,Piece, PiecesScored).
    % validate_not_captured_piece(Id,Piece, PiecesScored).
    % PieceStregth is Piece.


player_move_position_choice_controller(Positions, Choice):-
    write('Choose your next move!'), nl,
    display_player_move_position_choice_menu(Positions, 1),
    get_char(InputChar),
    skip_line, 
    char_code(InputChar, InputCode),  % Convert character to ASCII code
    Input is InputCode - 48,          % Convert ASCII to integer (assuming 0-9 input)
    validate_position_choice_menu(Input,Positions, Choice).

/*
Next Move Menu controller for bot move
*/

bot_move_controller( _BotId, NextPlayerType):- NextPlayerType == 'Human',
    write('Press ANY KEY to allow the Bot player to make the next move!'),nl,
    read_bot_input.

bot_move_controller( BotId, NextPlayerType):- NextPlayerType == 'Computer',
    format('Press ANY KEY to allow Bot ~d to make the next move!', [BotId]),nl,
    read_bot_input.

read_bot_input:-
    get_char(_InputChar),
    skip_line.
    

/*
validate input from user
*/

% validate MAIN menu input

validate_choice_main_menu('1', 1, ConfigurationList):- !, main_menu_controller(1, ConfigurationList).
validate_choice_main_menu('2', 2, _):- write('Goodbye!'), !, fail.
validate_choice_main_menu(_, _Choice, ConfigurationList):-
write('Invalid choice, please try again.'), nl,
    main_menu_controller(ConfigurationList).


% validate TYPE PLAYER menu input

validate_choice_player_type_menu('1', ChoiceList):- !, player_type_menu_controller(1, ChoiceList).
validate_choice_player_type_menu('2', ChoiceList):- !, player_type_menu_controller(2, ChoiceList).
validate_choice_player_type_menu('3', ChoiceList):- !, player_type_menu_controller(3, ChoiceList).
validate_choice_player_type_menu('4', _):- write('Goodbye!'), !, fail.
validate_choice_player_type_menu(_, ChoiceList):-
write('Invalid choice, please try again.'), nl,
    player_type_menu_controller(ChoiceList).


% validate DIFFICULTY menu input

validate_choice_dif_menu('1', 1).
validate_choice_dif_menu('2', 2).
validate_choice_dif_menu('3', 3):- write('Goodbye!'), !, fail.
validate_choice_dif_menu(_, Choice):- 
    write('Invalid choice, please try again.'), nl,
        difficulty_menu_controller(Choice).

% validate BOT DIFFICULTY menu input

validate_choice_bot_dif_menu('1', 1):- !.
validate_choice_bot_dif_menu('2', 2):- !.
validate_choice_bot_dif_menu('3', 3):- write('Goodbye!'), !, fail.
validate_choice_bot_dif_menu(_, Choice):-
    write('Invalid choice, please try again.'), nl,
    bot_difficulty_menu_controller(Choice).



% validate piece choice input

validate_piece_choice_menu(Id,'1', 1, PiecesScored):- \+(member(Id-1, PiecesScored)), !.
validate_piece_choice_menu(Id,'2', 2, PiecesScored):- \+(member(Id-2, PiecesScored)), !.
validate_piece_choice_menu(Id,'3', 3, PiecesScored):- \+(member(Id-3, PiecesScored)), !.
validate_piece_choice_menu(Id,'4', 4, PiecesScored):- \+(member(Id-4, PiecesScored)), !.
validate_piece_choice_menu(Id,'5', 5, PiecesScored):- \+(member(Id-5, PiecesScored)), !.
validate_piece_choice_menu(Id, _P, Piece, PiecesScored):- 
    write('Piece must be valid!'),nl,
    player_move_piece_choice_controller(Id,Piece, PiecesScored).

% validate position choice input

validate_position_choice_menu(Input, Possibilities,Choice):- 
    length(Possibilities, NumPossibilities),
    Input >= 1,
    Input =< NumPossibilities,
    nth1(Input, Possibilities, Choice), !.

validate_position_choice_menu(_, Possibilities, Choice):- 
    write('You must choose one of the possible moves!'),nl,
    player_move_position_choice_controller(Possibilities, Choice).


% get the position of a piece on the board
piece_position(Board, Piece, Row, Col) :-
    nth1(Row, Board, RowList),       % Get the row (1-based index)
    nth1(Col, RowList, Cell),        % Get the column (1-based index)
    member(Piece, Cell).

% get possible Col positions for next Human player move

% when piece is in column one for player 1
getCols(1,Col, _Cols, ColPositions):- Col =:= 1,
    NewCol is Col + 1,
    ColPositions = ['Side'-Col, 'Forward'-NewCol ], !.

% when piece is in the last column for player 2
getCols(2,Cols, Cols, ColPositions):-
    NewCol is Cols - 1,
    ColPositions = ['Forward'-NewCol, 'Side'-Cols ], !.

% when piece is in a column in the middle of the board, for player 1
getCols(1,Col, _Cols, ColPositions):- 
    ColF is Col + 1,
    ColB is Col-1,
    ColPositions = ['Back'-ColB, 'Side'-Col, 'Forward'-ColF ].

% when piece is in a column in the middle of the board,for player 2
getCols(2,Col, _Cols, ColPositions):- 
    ColB is Col + 1,
    ColF is Col-1,
    ColPositions = ['Forward'-ColF, 'Side'-Col, 'Back'-ColB ].


change_row(_Row, NewRow, 'Side'-Col, 'Side'-Col-NewRow).
change_row(Row, _NewRow, Action-Col, Action-Col-Row).

% Get Rows for possible positions when Row is not 2
getRows(Row, Rows, ColPositions, Positions):- Row =\= Rows, % Row is 1
    NewRow is Row + 1,
    maplist(change_row(Row,NewRow), ColPositions, Positions).
    
% Get Rows for possible positions when Row is  2
getRows(Rows, Rows, ColPositions, Positions):-
    NewRow is Rows - 1,
    maplist(change_row(Rows,NewRow), ColPositions, Positions).

% Get possible positions for piece that is on the board
get_possible_piece_positions(Id,Board, Piece, Positions, RowO, ColO):-
    piece_position(Board, Piece, Row, Col),
    Cols is 4,
    Rows is 2,
    getCols(Id,Col,Cols, ColPositions),
    getRows(Row, Rows, ColPositions, Positions),
    RowO is Row,
    ColO is Col,!.

% Get possible positions for piece NOT on the board for player 1
get_possible_piece_positions(1,_Board, _Piece, Positions, RowO, ColO):-
    Positions = ['Hatch-Left'-1-1, 'Hatch-Rigth'-1-2],
    RowO is 0,
    ColO is 0.

% Get possible positions for piece NOT on the board for player 2
get_possible_piece_positions(2,_Board, _Piece, Positions, RowO, ColO):-
    Positions = ['Hatch-Right'-4-1, 'Hatch-Left'-4-2],
    RowO is 0,
    ColO is 0.


% pieces_in_position(+Board, +Row, +Col, -Pieces).
% This predicate receives the Row and Column and searches in the Board for the stack of pieces in that position
% if Col is 0, piece is being hatched or score by player 2
pieces_in_position(Board, Row, Col, Pieces):-
    nth1(Row, Board, RowList),
    nth1(Col, RowList, Pieces).

% sum_list(+List, -Sum)
% this predicate receives a list and sums the values
sum_list([], 0).
sum_list([W|T], Total) :-
    sum_list(T, Rest),
    Total is W + Rest.

% can_move(+Piece, +Pieces)
% A piece can only move if the pieces on top are not heavier than the strength of the piece
can_move(Piece, Pieces):-
    _-Strength = Piece,
    findall(Weight, (member(_-Weight, Pieces), Weight < Strength), WeightList),  % Extract all of the weights from the other pieces on top of the piece
    sum_list(WeightList, SumWeight),
    SumWeight < Strength.

% can_move_into(+Piece ,+PiecesInOriginalPosition , +PiecesInFinalPosition)
% this predicate receives a piece, the pieces on the stack of the piece
% and the stack of pieces in the position where the piece is trying to move
% if the slot is empty, the piece can go there if it can move
can_move_into(Piece, Pieces, []):-
can_move(Piece, Pieces).

% if the piece has the strength to push the stack of pieces in the slot, it can go to that position
can_move_into(Piece, Pieces, PiecesF):-
can_move(Piece, Pieces),
can_push(Piece, PiecesF).

% if the pieces on the slot are heavy enough for the piece to climb to the top, the piece can move to the slot
can_move_into(Piece, Pieces, PiecesF):-
can_move(Piece, Pieces),
can_climb_top(Piece, PiecesF).

% if the piece can climb on the stack on the slot and push some pieces away, it can move to the slot
can_move_into(Piece, Pieces, PiecesF):-
can_move(Piece, Pieces),
can_climb_middle(Piece, PiecesF).

% can_push(+Piece , +Pieces)
% this predicate receives a piece and a stack of pieces,
% the piece can push the stack away if the strength of the piece is higher than the sum of the
% weights of the pieces in the stack
can_push(Piece, Pieces):-
    _-Strength = Piece,
    findall(Weight, (member(_-Weight, Pieces)), WeightList),  % Extract all of the weights from the stack of pieces
    sum_list(WeightList, SumWeight),
    Strength >= SumWeight.

% can_climb_piece(+Piece, +OtherPiece)
% A piece can climb another piece if the strength of the piece is lower than the weight of the other piece
can_climb_piece(Piece, OtherPiece):-
    _-Strength = Piece,
    _-Weight = OtherPiece,
    Weight > Strength.

% can_climb_top(+Piece, +Pieces)
% If the piece on top of a stack of pieces is heavier than the strength of the piece, it can climb to the top
can_climb_top(Piece, Pieces):-
    last(Pieces, Top),
    _-Strength = Piece,
    _-Weight = Top,
    Weight > Strength.

% can_climb_middle(+Piece, +Pieces)
% if a piece is weaker than the pieces in the bottom of the stack but stronger than the ones in the top,
% the piece can climb some places in the stack and push away the lighter pieces
can_climb_middle(_, []).
can_climb_middle(Piece, Pieces):-
    _-Strength = Piece,
    findall(Weight, (member(_-Weight, Pieces), Strength >= Weight), WeightList),  % Extract all of the weights of the pieces weaker or equally stronger than the piece
    sum_list(WeightList, SumWeight),    
    Strength >= SumWeight. % if the piece can push away the pieces that are not stronger than it, it can climb to the stack and push away the other pieces


remove_piece(_, [], []).
remove_piece(P, [P|_], []).

% Removes a piece from a stack of turtles (a list of pieces)
remove_piece(P, [H|T], [H|TResult]) :-
    P \= H,
    remove_piece(P, T, TResult).
/*
    Updates a row
    1. Takes the row in the board
    2. Updates the row
    3. Replaces the row
*/
remove_piece_at(Row, Col, Piece, Board, NewBoard) :-
    nth1(Row, Board, Line, RestRows),  
    update_row(Col, Piece, Line, UpdatedRow), 
    nth1(Row, NewBoard, UpdatedRow, RestRows). 

/*
    Updates a specific row
    1. Takes the sub-list of the row
    2. Removes elements to the right in the sub-list
    3. Replaces the sub-list in the row
*/
update_row(Col, Piece, Row, UpdatedRow) :-
    nth1(Col, Row, SubRow, RestSubRows),
    remove_piece(Piece, SubRow, UpdatedSubRow), 
    nth1(Col, UpdatedRow, UpdatedSubRow, RestSubRows).

/*
    Removes all the pieces in a specific cell of the board
    1. Picks the row of the board
    2. Updates the row by removing all the pieces in that cell
    3. Replaces that row in the board
*/
remove_all_pieces_at(Row, Col, Board, NewBoard) :-
    nth1(Row, Board, Line, RestRows), 
    update_row_remove_all(Col, Line, UpdatedRow),
    nth1(Row, NewBoard, UpdatedRow, RestRows).  

/*
    Updates a row by removing all the pieces from a certain column
    1. Ignores the content of the cell in the column
    2. Replaces the cell with an empty list
*/
update_row_remove_all(Col, Row, UpdatedRow) :-
    nth1(Col, Row, _, RestSubRows),       
    nth1(Col, UpdatedRow, [], RestSubRows). 
/*
    Updates a certain row
    1. Picks the row of the board
    2. Updates the row
    3. Replaces the line in the board
*/
add_pieces_at(Row, Col, Pieces, Board, UpdatedBoard) :-
    nth1(Row, Board, Line, RestRows),
    update_row_with_pieces(Col, Pieces, Line, UpdatedRow), 
    nth1(Row, UpdatedBoard, UpdatedRow, RestRows).

/* 
    Updates a specific row, by adding pieces
    1. Picks a sub-list of the row 
    2. Adds the new pieces to the sub-list
    3. Replaces the sub-list in the row
*/
update_row_with_pieces(Col, Pieces, Row, UpdatedRow) :-
    nth1(Col, Row, SubRow, RestSubRows),
    append(SubRow, Pieces, UpdatedSubRow),  
    nth1(Col, UpdatedRow, UpdatedSubRow, RestSubRows). 

/* 
    move_validator(+GameState, +Piece, +Move) receives the move, piece and gamestate and checks if the move is possible.
    For each possible case, there is a move_validator predicate to validate it.
    A validation common to all cases is: the Final Row has the value 1 or 2 and the piece must belong to the current player.
*/
% validate when player 1 wants to score a piece 
% the player must then be 1, the final and original columns must be 5 and 4
% the piece must be present in the original position
move_validator(GameState, Player-Turtle,RowO-RowF-ColO-ColF):- ColF =:= 5, Player =:= 1, ColO =:= 4,
    between(1, 2, RowO),
    between(1, 2, RowF),
    RowO =:= RowF,
    [Board, CurrentPlayer, _NP] = GameState,
    [Id|_T] = CurrentPlayer,
    Id =:= Player,
    pieces_in_position(Board, RowO, ColO, Pieces),
    member(Player-Turtle, Pieces),!.

% validate when player 2 wants to score a piece 
% the player must then be 2, the final and original columns must be 0 and 1
% the piece must be present in the original position
move_validator(GameState, Player-Turtle,RowO-RowF-ColO-ColF):- ColF =:= 0, Player =:= 2, ColO =:= 1,
    between(1, 2, RowO),
    between(1, 2, RowF),
    RowO =:= RowF,
    [Board, CurrentPlayer, _NP] = GameState,
    [Id|_T] = CurrentPlayer,
    Id =:= Player,
    pieces_in_position(Board, RowO, ColO, Pieces),
    member(Player-Turtle, Pieces),!.

% validate when player 1 wants to hatch a turtle
% the player must then be 1, the final and original columns must be 1 and 0
% the piece must be able to be hatched to the desired position
% the hatched piece cannot be already in the scored pieces list
move_validator(GameState, Player-Turtle,RowO-RowF-ColO-ColF):- ColO =:= 0, ColF =:= 1, RowO =:= 0, Player =:= 1,
    between(1, 2, RowF),
    ColO =\= ColF,
    [Board, CurrentPlayer, _NP] = GameState,
    \+ piece_position(Board, Player-Turtle, _R, _C),
    [Id|_T] = CurrentPlayer,
    last(CurrentPlayer, ScoredList),
    Id =:= Player,
    \+ member(Player-Turtle, ScoredList),
    pieces_in_position(Board, RowF, ColF, PiecesF),
    Pieces = [Player-Turtle],
    can_move_into(Player-Turtle, Pieces, PiecesF), !.

% validate when player 2 wants to hatch a turtle
% the player must then be 2, the final and original columns must be 4 and 0
% the piece must be able to be hatched to the desired position
% the hatched piece cannot be already in the scored pieces list
move_validator(GameState, Player-Turtle,RowO-RowF-ColO-ColF):- ColO =:= 0, ColF =:= 4, RowO =:= 0, Player =:= 2,
    between(1, 2, RowF),
    ColO =\= ColF,
    [Board, CurrentPlayer, _NP] = GameState,
    \+ piece_position(Board, Player-Turtle, _R, _C),
    [Id|_T] = CurrentPlayer,
    Id =:= Player,
    last(CurrentPlayer, ScoredList),
    \+ member(Player-Turtle, ScoredList),
    pieces_in_position(Board, RowF, ColF, PiecesF),
    Pieces = [Player-Turtle],
    can_move_into(Player-Turtle, Pieces, PiecesF), !.


% validate when a player wants to move a piece
% since there are not diagonal moves, the final and original columns must be different but the rows equal. this is a vertical move
% the piece must be able to be moved to the desired position
move_validator(GameState, Player-Turtle,RowO-RowF-ColO-ColF):-
    between(1, 2, RowO),
    between(1, 2, RowF),
    between(1, 4, ColO),
    between(1, 4, ColF),
    RowO =:= RowF,
    ColO =\= ColF,
    abs(ColO - ColF) =:= 1,
    [Board, CurrentPlayer, _NP] = GameState,
    [Id|_T] = CurrentPlayer,
    Id =:= Player,
    pieces_in_position(Board, RowO, ColO, Pieces),
    member(Player-Turtle, Pieces),
    pieces_in_position(Board, RowF, ColF, PiecesF),
    can_move_into(Player-Turtle, Pieces, PiecesF), !.

% validate when a player wants to move a piece
% since there are not diagonal moves, the final and original rows must be different but the columns equal. this is a horizontal move
% the piece must be able to be moved to the desired position
move_validator(GameState, Player-Turtle,RowO-RowF-ColO-ColF):-
    between(1, 2, RowO),
    between(1, 2, RowF),
    between(1, 4, ColO),
    between(1, 4, ColF),
    RowO =\= RowF,
    ColO =:= ColF,
    [Board, CurrentPlayer, _NP] = GameState,
    [Id|_T] = CurrentPlayer,
    Id =:= Player,
    pieces_in_position(Board, RowO, ColO, Pieces),
    member(Player-Turtle, Pieces),
    pieces_in_position(Board, RowF, ColF, PiecesF),
    can_move_into(Player-Turtle, Pieces, PiecesF), !.


/*
Append a list of pieces to the list of the player's scored pieces
The pieces are appended if they were pushed off in the column corresponding to the score column for the respective player.
The pieces are appended if they belong to the player
*/

% Update the score list for a bot player 2
append_score(Player, Pieces, UpdatedPlayer, Col):-
    [Id, 'Computer', Dif, ScoreList] = Player,
    Col =:= 0,
    Id =:= 2,
    findall(P-Weight, (member(P-Weight, Pieces), P =:= Id), PieceList),
    append(PieceList, ScoreList, NewList),
    UpdatedPlayer = [Id, 'Computer', Dif, NewList],!.

% Update the score list for a bot player 1
append_score(Player, Pieces, UpdatedPlayer, Col):-
    [Id, 'Computer', Dif, ScoreList] = Player,
    Col =:= 5,
    Id =:= 1,
    findall(P-Weight, (member(P-Weight, Pieces), P =:= Id), PieceList),
    append(PieceList, ScoreList, NewList),
    UpdatedPlayer = [Id, 'Computer', Dif, NewList],!.

% Update the score list for a human player 1
append_score(Player, Pieces, UpdatedPlayer, Col):-
    [Id, 'Human', ScoreList] = Player,
    Col =:= 5,
    Id =:= 1,
    findall(P-Weight, (member(P-Weight, Pieces), P =:= Id), PieceList),
    append(PieceList, ScoreList, NewList),
    UpdatedPlayer = [Id, 'Human', NewList],!.

% Update the score list for human player 2
append_score(Player, Pieces, UpdatedPlayer, Col):-
    [Id, 'Human', ScoreList] = Player,
    Col =:= 0,
    Id =:= 2,
    findall(P-Weight, (member(P-Weight, Pieces), P =:= Id), PieceList),
    append(PieceList, ScoreList, NewList),
    UpdatedPlayer = [Id, 'Human', NewList],!.

% If none of the above predicates were used, the player stays the same: no pieces are appended
append_score(Player, _Pieces, Player, _Col).

/*
    perform_move_changes(+GameState, +Move, -NewGameState) receives a valid move and a game state and performs the changes to the board
    and to the players. The changes are kept in the NewGameState.
    The moves are represented in the format: Player-Turtle-RowO-RowF-ColO-ColF.
    After changing the Board, the line NewGameState = [UpdatedBoard, NextPlayer, CurrentPlayer] is used to change the current player for the next move

*/

% Changes in board for turtle(s) moving into an empty space
perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):-
    [Board, CurrentPlayer, NextPlayer] = GameState,
    pieces_in_position(Board, RowO, ColO, Pieces),
    pieces_in_position(Board, RowF, ColF, PiecesF),
    length(PiecesF, 0),
    remove_piece_at(RowO,ColO, Player-Turtle, Board, NewBoard),
    findall(P-Weight, (member(P-Weight, Pieces), Turtle >= Weight), PieceList),
    add_pieces_at(RowF, ColF, PieceList, NewBoard, FinalBoard),
    NewGameState = [FinalBoard, NextPlayer, CurrentPlayer],!.


% push turtles into a higher column, this predicate attends for basic push cases and chain reactions
perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):-
    [Board, _CurrentPlayer, _NextPlayer] = GameState,
    pieces_in_position(Board, RowO, ColO, Pieces),
    pieces_in_position(Board, RowF, ColF, PiecesF),
    ColO < ColF,
    can_climb_middle(Player-Turtle, PiecesF),
    findall(P-Weight, (member(P-Weight, Pieces), Turtle >= Weight), PieceList),

    remove_piece_at(RowO,ColO, Player-Turtle, Board, NewBoard),
    push(GameState, RowO, ColO, NewBoard, PieceList, 1, NewGameState), !.

% push turtles into a lower column, this predicate attends for basic push cases and chain reactions
perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):-
    [Board, _CurrentPlayer, _NextPlayer] = GameState,
    pieces_in_position(Board, RowO, ColO, Pieces),
    pieces_in_position(Board, RowF, ColF, PiecesF),
    ColO > ColF,
    can_climb_middle(Player-Turtle, PiecesF),
    findall(P-Weight, (member(P-Weight, Pieces), Turtle >= Weight), PieceList),

    remove_piece_at(RowO,ColO, Player-Turtle, Board, NewBoard),
    push(GameState, RowO, ColO, NewBoard, PieceList, 0, NewGameState),!.

    
% Changes in board for turtle hatching (moving a piece onto the board) when no pieces are in the Final position
% when hatching, the original row and column are 0
perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):- RowO =:= 0, ColO =:= 0,
    [Board, CurrentPlayer, NextPlayer] = GameState,
    pieces_in_position(Board, RowF, ColF, PiecesF),
    length(PiecesF, 0),
    PieceList = [Player-Turtle],
    add_pieces_at(RowF, ColF, PieceList, Board, FinalBoard),
    NewGameState = [FinalBoard, NextPlayer, CurrentPlayer],!.


% Climbing/pushing changes in board for turtle hatching when there are pieces in the Final position for player 1
perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):- RowO =:= 0, ColO =:= 0, 

    ColF =:= 1,
    [Board, _CurrentPlayer, _NextPlayer] = GameState,
    PieceList = [Player-Turtle],
    push(GameState, RowF, 0, Board, PieceList, 1, NewGameState),!.


% Climbing/pushing changes in the board for turtle hatching when there are pieces in the Final position for player 2
perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):- RowO =:= 0, ColO =:= 0, 

    ColF =:= 4,
    [Board, _CurrentPlayer, _NextPlayer] = GameState,
    PieceList = [Player-Turtle],
    push(GameState, RowF, 5, Board, PieceList, 0, NewGameState),!.

 % push turtles in space next to current position, horizontally 
perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):- RowO =:= 0, ColO =:= 0, 

    [Board, CurrentPlayer, NextPlayer] = GameState,
    pieces_in_position(Board, RowF, ColF, PiecesF),
    RowO \= RowF,
    can_push(Player-Turtle, PiecesF),
    remove_all_pieces_at(RowF, ColF, Board, UpdatedBoard),
    PieceList = [Player-Turtle],
    add_pieces_at(RowF, ColF, PieceList, UpdatedBoard, FinalBoard),
    NewGameState = [FinalBoard, NextPlayer, CurrentPlayer],!.


% changes in board for turtle(s) moving into an occupied space - climbing the pieces
perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):-
    [Board, CurrentPlayer, NextPlayer] = GameState,
    pieces_in_position(Board, RowO, ColO, Pieces),
    pieces_in_position(Board, RowF, ColF, PiecesF),
    can_climb_top(Player-Turtle, PiecesF),
    remove_piece_at(RowO,ColO, Player-Turtle, Board, NewBoard),
    findall(P-Weight, (member(P-Weight, Pieces), Turtle >= Weight), PieceList),
    add_pieces_at(RowF, ColF, PieceList, NewBoard, FinalBoard),
    NewGameState = [FinalBoard, NextPlayer, CurrentPlayer],!.



%changes in board for turtle(s) moving into an occupied space - pushing pieces horizontally
perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):-
    [Board, CurrentPlayer, NextPlayer] = GameState,
    pieces_in_position(Board, RowO, ColO, Pieces),
    pieces_in_position(Board, RowF, ColF, PiecesF),
    RowO =\= RowF,
    can_climb_middle(Player-Turtle, PiecesF),
    remove_piece_at(RowO,ColO, Player-Turtle, Board, NewBoard),
    remove_all_pieces_at(RowF, ColF, NewBoard, UpdatedBoard),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle < Weight), PieceFList),
    findall(P-Weight, (member(P-Weight, Pieces), Turtle >= Weight), PieceList),
    add_pieces_at(RowF, ColF, PieceFList, UpdatedBoard, UpdBoard),
    add_pieces_at(RowF, ColF, PieceList, UpdBoard, FinalBoard),
    NewGameState = [FinalBoard, NextPlayer, CurrentPlayer],!.

    
% push turtles in column 4 beyond score line
perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):-

    [Board, CurrentPlayer, NextPlayer] = GameState,
    pieces_in_position(Board, RowO, ColO, Pieces),
    pieces_in_position(Board, RowF, ColF, PiecesF),
    ColO =\= ColF,
    can_climb_middle(Player-Turtle, PiecesF),
    ColO =:= 3,
    ColF =:= 4,
    remove_piece_at(RowO,ColO, Player-Turtle, Board, NewBoard),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle < Weight), PieceFList),
    remove_all_pieces_at(RowF, ColF, NewBoard, UpdatedBoard),
    add_pieces_at(RowF, ColF, PieceFList, UpdatedBoard, UpdatedBoard2),
    findall(P-Weight, (member(P-Weight, Pieces), Turtle >= Weight), PieceList),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle >= Weight), PieceScoreList),
    append_score(CurrentPlayer, PieceScoreList, UptCurrentPlayer, 5),
    append_score(NextPlayer, PieceScoreList, UptNextPlayer, 5),
    add_pieces_at(RowF, ColF, PieceList, UpdatedBoard2, FinalBoard),
    NewGameState = [FinalBoard, UptNextPlayer, UptCurrentPlayer],!.

% push turtles in column 1 beyond score line
perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):-

    [Board, CurrentPlayer, NextPlayer] = GameState,
    pieces_in_position(Board, RowO, ColO, Pieces),
    pieces_in_position(Board, RowF, ColF, PiecesF),
    ColO =\= ColF,
    can_climb_middle(Player-Turtle, PiecesF),
    ColF =:= 1,
    remove_piece_at(RowO,ColO, Player-Turtle, Board, NewBoard),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle < Weight), PieceFList),
    remove_all_pieces_at(RowF, ColF, NewBoard, UpdatedBoard),
    add_pieces_at(RowF, ColF, PieceFList, UpdatedBoard, UpdatedBoard2),
    findall(P-Weight, (member(P-Weight, Pieces), Turtle >= Weight), PieceList),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle >= Weight), PieceScoreList),
    append_score(CurrentPlayer, PieceScoreList, UptCurrentPlayer, 0),
    append_score(NextPlayer, PieceScoreList, UptNextPlayer, 0),
    add_pieces_at(RowF, ColF, PieceList, UpdatedBoard2, FinalBoard),
    NewGameState = [FinalBoard, UptNextPlayer, UptCurrentPlayer],!.


% score move for player 2
perform_move_changes(GameState, Player-Turtle-RowO-_-ColO-ColF, NewGameState):-

    [Board, CurrentPlayer, NextPlayer] = GameState,
    pieces_in_position(Board, RowO, ColO, Pieces),
    findall(Player-Weight, (member(Player-Weight, Pieces), Turtle >= Weight), PieceList),
    ColF =:= 0,
    remove_piece_at(RowO,ColO, Player-Turtle, Board, FinalBoard),
    append_score(CurrentPlayer, PieceList, UptCurrentPlayer, 0),
    append_score(NextPlayer, PieceList, UptNextPlayer, 0),
    NewGameState = [FinalBoard, UptNextPlayer, UptCurrentPlayer],!.


% score move for player 1
perform_move_changes(GameState, Player-Turtle-RowO-_-ColO-ColF, NewGameState):-

    [Board, CurrentPlayer, NextPlayer] = GameState,
    pieces_in_position(Board, RowO, ColO, Pieces),
    findall(Player-Weight, (member(Player-Weight, Pieces), Turtle >= Weight), PieceList),
    ColF =:= 5,
    remove_piece_at(RowO,ColO, Player-Turtle, Board, FinalBoard),
    append_score(CurrentPlayer, PieceList, UptCurrentPlayer, 5),
    append_score(NextPlayer, PieceList, UptNextPlayer, 5),
    NewGameState = [FinalBoard, UptNextPlayer, UptCurrentPlayer],!.

% push(+Row, +Col, +Board, -NewBoard, +Pieces, +Dir)
/*
    Push takes a stack of pieces and if it can push the next stack,
    it pushes/climbs it and creates a chain reaction (the next stack of pieces can also push or climb another stack, etc...).
    This 2 clauses of push are referent to the case where the stack being pushed
    doesnt need to push or climb more pieces because the slot is empty.
    - case where the movement is up with the columns:
*/
push(GameState, Row, Col, Board, Pieces, Dir, NewGameState):-
    Dir =:= 1,
    ColF is Col + 1,
    pieces_in_position(Board, Row, ColF, PiecesF),
    length(PiecesF, 0),
    add_pieces_at(Row, ColF, Pieces, Board, NewBoard),
    [_, CurrentPlayer, NextPlayer] = GameState,
    NewGameState = [NewBoard, NextPlayer, CurrentPlayer],
    !.

% case where the movement is down with the columns:
push(GameState, Row, Col, Board, Pieces, Dir, NewGameState):-
    Dir =:= 0,
    ColF is Col - 1,
    pieces_in_position(Board, Row, ColF, PiecesF),
    length(PiecesF, 0),
    add_pieces_at(Row, ColF, Pieces, Board, NewBoard),
    [_, CurrentPlayer, NextPlayer] = GameState,
    NewGameState = [NewBoard, NextPlayer, CurrentPlayer],!.

% if the column is 4, the last slot of the board was achieved, there are no more pieces to push or climb
% the pieces pushed are then removed from the board and added to the scored pieces list of the player if it is the case
% case where the movement is up with the columns:
push(GameState, _, Col, Board, Pieces, Dir, NewGameState):-
    Dir =:= 1,
    Col =:= 4,
    [_, CurrentPlayer, NextPlayer] = GameState,
    append_score(CurrentPlayer, Pieces, UptCurrentPlayer, 5),
    append_score(NextPlayer, Pieces, UptNextPlayer, 5),
    NewGameState = [Board, UptNextPlayer, UptCurrentPlayer],
    !.

% case where the movement is down with the columns:
push(GameState, _, Col, Board, Pieces, Dir, NewGameState):-
    Dir =:= 0,
    Col =:= 1,
    [_, CurrentPlayer, NextPlayer] = GameState,
    append_score(CurrentPlayer, Pieces, UptCurrentPlayer, 0),
    append_score(NextPlayer, Pieces, UptNextPlayer, 0),
    NewGameState = [Board, UptNextPlayer, UptCurrentPlayer],!.

% when moving a piece(s), if the amount of pieces being pushed is 0,
% its because the original stack of pieces could climb the encountered pieces
% case where the movement is up with the columns:
push(GameState, Row, Col, Board, Pieces, Dir, NewGameState):-
    Dir =:= 1,
    [Piece | _T] = Pieces,
    _-Turtle = Piece,
    ColF is Col + 1,
    pieces_in_position(Board, Row, ColF, PiecesF),
    can_climb_middle(Piece, PiecesF),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle >= Weight), PiecesPushed),
    length(PiecesPushed, 0),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle < Weight), PiecesNotPushed),

    remove_all_pieces_at(Row, ColF, Board, Board1),
    add_pieces_at(Row, ColF, PiecesNotPushed, Board1, Board2),
    add_pieces_at(Row, ColF, Pieces, Board2, NewBoard),
    [_, CurrentPlayer, NextPlayer] = GameState,
    NewGameState = [NewBoard, NextPlayer, CurrentPlayer],
    !.

% case where the movement is down with the columns:
push(GameState, Row, Col, Board, Pieces, Dir, NewGameState):-
    Dir =:= 0,
    [Piece | _T] = Pieces,
    _-Turtle = Piece,
    ColF is Col - 1,
    pieces_in_position(Board, Row, ColF, PiecesF),
    can_climb_middle(Piece, PiecesF),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle >= Weight), PiecesPushed),
    length(PiecesPushed, 0),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle < Weight), PiecesNotPushed),

    remove_all_pieces_at(Row, ColF, Board, Board1),
    add_pieces_at(Row, ColF, PiecesNotPushed, Board1, Board2),
    add_pieces_at(Row, ColF, Pieces, Board2, NewBoard),
    [_, CurrentPlayer, NextPlayer] = GameState,
    NewGameState = [NewBoard, NextPlayer, CurrentPlayer],
    !.

% when moving a piece(s), if pieces are pushed, the predicate is called recursively
% to perform the changes to the board of the chain reaction of subsequent pushes and climbs
% case where the movement is up with the columns:
push(GameState, Row, Col, Board, Pieces, Dir, NewGameState):-
    Dir =:= 1,
    [Piece | _T] = Pieces,
    _-Turtle = Piece,
    ColF is Col + 1,
    pieces_in_position(Board, Row, ColF, PiecesF),
    can_climb_middle(Piece, PiecesF),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle >= Weight), PiecesPushed),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle < Weight), PiecesNotPushed),
    remove_all_pieces_at(Row, ColF, Board, Board1),
    add_pieces_at(Row, ColF, PiecesNotPushed, Board1, Board2),
    add_pieces_at(Row, ColF, Pieces, Board2, Board3),
    push(GameState, Row, ColF, Board3, PiecesPushed, Dir, NewGameState),!.

% case where the movement is down with the columns:
push(GameState, Row, Col, Board, Pieces, Dir, NewGameState):-
    Dir =:= 0,
    [Piece | _T] = Pieces,
    _-Turtle = Piece,
    ColF is Col - 1,
    pieces_in_position(Board, Row, ColF, PiecesF),
    can_climb_middle(Piece, PiecesF),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle >= Weight), PiecesPushed),
    findall(P-Weight, (member(P-Weight, PiecesF), Turtle < Weight), PiecesNotPushed),
    remove_all_pieces_at(Row, ColF, Board, Board1),
    add_pieces_at(Row, ColF, PiecesNotPushed, Board1, Board2),
    add_pieces_at(Row, ColF, Pieces, Board2, Board3),
    push(GameState, Row, ColF, Board3, PiecesPushed, Dir, NewGameState),!.

/*
    if a piece is being pushed, but cannot move to a slot because it cannot push or climb the pieces in that slot,
    the piece gets taken away from the board and the turtle returns to the players nest
    - case where the movement is up with the columns:
*/
push(GameState, Row, Col, Board, Pieces, Dir, NewGameState):-
    Dir =:= 1,
    [Piece | _T] = Pieces,
    ColF is Col + 1,
    pieces_in_position(Board, Row, ColF, PiecesF),
    \+ can_climb_middle(Piece, PiecesF),
    [_, CurrentPlayer, NextPlayer] = GameState,
    NewGameState = [Board, NextPlayer, CurrentPlayer],
    !.

% case where the movement is down with the columns:
push(GameState, Row, Col, Board, Pieces, Dir, NewGameState):-
    Dir =:= 0,
    [Piece | _T] = Pieces,
    ColF is Col - 1,
    pieces_in_position(Board, Row, ColF, PiecesF),
    \+ can_climb_middle(Piece, PiecesF),
    [_, CurrentPlayer, NextPlayer] = GameState,
    NewGameState = [Board, NextPlayer, CurrentPlayer],
    !.



/*
    The `move/3` predicate executes a player's move in the game and updates the game state.
    The `move_validator/4` predicate is called to ensure the provided move (`Player-Turtle-RowO-RowF-ColO-ColF`) is valid.
    The `perform_move_changes/3` predicate applies the move's effects, updating the board and possibly, the player' score.
    The resulting game state is returned as `NewGameState`.
*/
move(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):-
    move_validator(GameState, Player-Turtle, RowO-RowF-ColO-ColF),
    perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState),
    !.


/*
    If the move_validator fails or if the perform_changes predicates fail, the move is 'canceled'.
    The New Game State is assigned the value of the Current Game State.
*/
move(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):-
    \+ move_validator(GameState, Player-Turtle, RowO-RowF-ColO-ColF),
    NewGameState = GameState,
    nl, write('The attempted move is invalid, give a valid move!'),nl.
    
move(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState):-
    move_validator(GameState, Player-Turtle, RowO-RowF-ColO-ColF),
    \+ perform_move_changes(GameState, Player-Turtle-RowO-RowF-ColO-ColF, NewGameState),
    NewGameState = GameState,
    nl, write('The attempted move is invalid, give a valid move!'),nl.
