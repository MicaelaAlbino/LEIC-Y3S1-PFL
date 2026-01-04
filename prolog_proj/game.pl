:- consult(controller).
:- use_module(library(lists)).
:- use_module(library(random)).

% board(-Board) This predicate creates an empty board to use in the game.
% The board is represented by a list, the list has 2 lists ,one list element per row, and each of the list element has 4 lists representing
% the 4 columns in each row
board([ [ [] , [] , [] , [] ] , [ [] , [] , [] , [] ] ]).

% build game configuration for Player vs Player
make_game_config([H | T], GameConfig):- length([H | T],L), L =:= 1, H =:= 3,
    P1 = [1, 'Human', []],
    P2 = [2, 'Human', []],
    GameConfig = [P1, P2].

% build game configuration for Player vs Bot
make_game_config([H | T], GameConfig):- length([H | T],L), L =:= 2, H =:= 1,
    P1 = [1, 'Human', []],
    [Dif | _Rest] = T,
    P2 = [2, 'Computer', Dif, []],
    GameConfig = [P1, P2].

% build game configuration for Bot vs Bot
make_game_config([H | T], GameConfig):- length([H | T],L), L =:= 3, H =:= 2,
    [Dif1, Dif2 | _Rest] = T,
    P1 = [1, 'Computer', Dif1, []],
    P2 = [2, 'Computer', Dif2, []],
    GameConfig = [P1, P2].

% menu(-GameConfig)
% present menu and build game configuration
menu(GameConfig):-
    main_menu_controller(ConfigurationList), !,
    make_game_config(ConfigurationList, GameConfig).

% initial_state(+GameConfig, -GameState).
/*
    Takes the Game Configuration list and builds the initial Game State
    Calls the board fact to make the board
    Player1 is the first player to make a move
    Each player is a list of Id (can be 1 or 2), Type (Human or Computer), 
    Difficulty level in the case of Bot players (can be 1 or 2),
    Score, that is, list of pieces that the played has moved past the scoring line
    The board is represented as a 3D list,
    where each innermost list corresponds to a cell
    and contains a stack of turtles at that position, arranged from bottom to top.
*/
initial_state(GameConfig, GameState):-
    [Player1, Player2] = GameConfig,
    board(Board), !,
    GameState = [Board, Player1, Player2].

% play/0
/*
    The main predicate to start the game. It performs the following steps:
    1. Calls the `menu/1` predicate to allow the user to configure the game, resulting in `GameConfig`.
    2. Initializes the game state using the `initial_state/2` predicate, which sets up the board and players based on `GameConfig`.
    3. Displays the initial game state using the `display_game/1` predicate.
    4. Enters the main game loop by calling `game_cycle/1`, which manages the sequence of turns and game progression.
*/
play:-
    menu(GameConfig),
    initial_state(GameConfig, GameState),
    display_game(GameState),
    game_cycle(GameState), !.

%game_cycle(+GameState)
/*
    This predicate manages the progression of the game by checking whether the game is over.
    It first checks if the game is over using the `game_over/2` predicate. 
    If the game has ended, it retrieves the `Winner`.
    The `display_board/1` predicate is called to display the final state of the board.
    The `congratulate/1` predicate is called to announce and congratulate the `Winner`.
*/
game_cycle(GameState):-
    game_over(GameState, Winner), !,
    [Board | _] = GameState,
    display_board(Board),
    congratulate(Winner).
/*
    This predicate handles the ongoing game loop when the current player is a human.
    It checks if the `CurrPlayer` is a human player.
    The `player_move_controller/2` predicate is called to allow the player to choose their move.
    The `move/3` predicate is then used to update the game state with the player's move, generating the `NewGameState`.
    The updated game state is displayed using `display_game/1`.
    Finally, the predicate recursively calls itself with the `NewGameState` to continue the game cycle.
*/
game_cycle(GameState):-
    [_Board , CurrPlayer, _NextPlayer] = GameState,
    [_, 'Human', _] = CurrPlayer,
    player_move_controller(GameState,Move),
    move(GameState, Move, NewGameState),
    display_game(NewGameState), !,
    game_cycle(NewGameState).

/*
    This predicate handles the ongoing game loop when the current player is a computer.
    The behaviour is similar to the predicate above.
    The `bot_move_controller/2` predicate is called to allow the bot to perform its move.
    The `choose_move/3` predicate selects the bot's move based on the current game state,
    associating it with the bot's difficulty level (`'Computer'-Level`).
*/
game_cycle(GameState):-
    [_Board , CurrPlayer, NextPlayer] = GameState,
    [BotId, 'Computer', Level, _] = CurrPlayer,
    [_, Type | _] = NextPlayer,
    bot_move_controller( BotId, Type),
    choose_move(GameState, Level, Move),
    move(GameState, Move, NewGameState),
    display_game(NewGameState), !,
    game_cycle(NewGameState).

% Checks if the Current player has enough pieces scored to win.
game_over(GameState, Winner):-
    [_Board, Winner, _Player2] = GameState,
    last(Winner, PiecesScored1),
    length(PiecesScored1, L),
    L > 2.

% Checks if the Next player has enough pieces scored to win.
game_over(GameState, Winner):-
    [_Board, _Player1, Winner] = GameState,
    last(Winner, PiecesScored2),
    length(PiecesScored2, L),
    L > 2.

% Checks if there are no valid moves for the Current player.
% If so, the game ends in a draw.
game_over(GameState, Winner):-
    [_, P, _] = GameState,
    valid_moves(GameState, M),
    M == [],
    [Id | _] = P,
    format('No moves left for player ~d ', [Id] ),
    Winner = 'Draw'.

% congratulate(+Winner) This predicate receives the string 'Draw' and calls display_winner to display the Draw
congratulate('Draw'):-
    display_winner('Draw').

% congratulate(+Winner) This predicate receives the game winner and calls the display_winner predicate with the Id (1 or 2 for player 1 or player 2)
congratulate(Winner):-
    [Id|_] = Winner,
    display_winner(Id).
    
% choose_move(+GameState, +Level, -Move)
/*
    Selects a move for the computer player based on the difficulty level.
    The `valid_moves/2` predicate is called to generate all the `ValidMoves` possible for the current `GameState`.
    The `choose_move/4` predicate is called to choose one of the possible moves based on the difficulty `Level` of the bot.
*/
choose_move(GameState, Level, Move):-
    valid_moves(GameState, ValidMoves),
    choose_move(Level, GameState, ValidMoves, Move).

/*
    Bot with difficulty level 1 choses a random move from `Moves`.
    `Moves`represents the list of valid moves.
    `Move`represents the selected move.
*/
choose_move(1, _GameState, Moves, Move):-
    random_select(Move, Moves, _Rest).
/*
    Bot with difficulty level 2 choses best move from `Moves`, using a greedy algorithm.
    The `evaluate_board` predicate is used to get the value of the `NewState` caused by the move (`Mv`) picked from the `Moves` list.
    From the moves with the best `Value` associated, a random move is selected.
*/
choose_move(2, GameState, Moves, Move):-
    setof(Value-Mv, NewState^( member(Mv, Moves),
    move(GameState, Mv, NewState),
    evaluate_board(NewState, Value) ), ScoredMoves),
    [ Val-_ | _] = ScoredMoves,
    findall(GoodMove, member(Val-GoodMove, ScoredMoves) , BestMoves),
    random_select(Move, BestMoves, _Rest).
    % last(ScoredMoves, _-Move).
    
/*
    valid_moves/2 finds all valid moves for the current player in the game.
    `Moves`is the output argument of the predicate, and represents a list of valid moves (Player-Piece-RowO-RowF-ColO-ColF).
    This predicate collects valid moves by iterating through possible pieces, origin and destination positions, 
    and applying the `move_validator` to ensure each move is valid.
*/
valid_moves(GameState, Moves):-
    [_, PlayerCurrent, _] = GameState,
    [Id | _] = PlayerCurrent,
    findall(Id-Piece-RowO-RowF-ColO-ColF, ( member(Piece, [1,2,3,4,5]), member(RowO, [0,1,2]), member(RowF, [1,2]), member(ColO, [0,1,2,3,4,5]), member(ColF, [0,1,2,3,4,5]), move_validator(GameState, Id-Piece, RowO-RowF-ColO-ColF)), Moves).

% The `evaluate_board/2` predicate determines the value of a given game state for the current player.
evaluate_board(NewGameState, Value):-
    [_,Player, _] = NewGameState,
    value(NewGameState, Player, Value).

/*
    The `value_aux/2` predicate computes a  value for the game state, factoring in scores,
    pieces, strength, and the amount of potential moves for both players.
    It performs the following steps:

    1: Extract Scores 
    The predicate starts by extracting the scores of both players from the game state (`GameState`). 
    It determines the lengths of their respective scoring lists to derive the current scores.

    2: Collect Pieces on the Board 
    All pieces on the board are identified by iterating over each cell of each row. 
    The pieces are divided into two groups: those belonging to the current player (`PlayerCurrTurtles`) and the opponent (`PlayerNextTurtles`).

    3: Count Player Pieces
    The number of pieces each player owns (`NumbPiecesPlayer` and `NumbPiecesPlayerNext`) is calculated.

    4: Calculate Total Strength
      The strengths of the pieces are summed for both players. 

    5: Determine Valid Moves**
    The valid moves for the game state are computed. 
    The moves are filtered to separate those available to each player, and the total count of moves is recorded.

    6: Compute Player Points
    Each player’s total points are calculated by summing their score, piece count, total strength, and number of valid moves.

    7: Evaluate the Game State 
    The `Value` of the game state is the difference between the current player’s points and the opponent’s points. 
    This `Value` indicates how favorable the game state is for the current player.

*/  
value_aux(GameState, Value):-

    [Board, Player, Pnext] = GameState,
    last(Player, ScoreList),
    last(Pnext, ScoreNextList),
    [Id1 | _] = Player,
    [Id2 | _] = Pnext,

    length(ScoreList, ScorePlayer),
    length(ScoreNextList, ScoreNextPlayer),

    findall(Piece, (
        member(Row, Board), 
        member(Cell, Row), 
        member(Piece, Cell)
    ), Pieces),
    findall(Id1-Turtle, (member(Id1-Turtle,Pieces)), PlayerCurrTurtles),
    findall(Id2-Turtle, (member(Id2-Turtle,Pieces)), PlayerNextTurtles),

    length(PlayerCurrTurtles, NumbPiecesPlayer),
    length(PlayerNextTurtles, NumbPiecesPlayerNext),

    findall(Strength, (member(_-Strength, PlayerCurrTurtles)), PlayerStrengthtList),  % Extract all of the strengths
    findall(Strength, (member(_-Strength, PlayerNextTurtles)), PlayerNextStrengthtList),  % Extract all of the strengths

    sumlist(PlayerStrengthtList, PlayerSumStrength),
    sumlist(PlayerNextStrengthtList, PlayerNextSumStrength),

    valid_moves(GameState,Moves),

    findall(Id1-_-_-_-_-_ , (member(Id1-_-_-_-_-_, Moves)), PlayerMoves),
    findall(Id2-_-_-_-_-_ , (member(Id2-_-_-_-_-_, Moves)), PlayerNextMoves),

    length(PlayerMoves, NumPlayerMoves),
    length(PlayerNextMoves, NumPlayerNextMoves),
    
    PlayerPoints is ScorePlayer * 8 + NumbPiecesPlayer + PlayerSumStrength + NumPlayerMoves,
    NextPlayerPoints is ScoreNextPlayer * 8 + NumbPiecesPlayerNext + PlayerNextSumStrength + NumPlayerNextMoves,
    Value is PlayerPoints - NextPlayerPoints.
    


state([[ [ [] , [] , [1-4, 1-2, 1-1] , [] ] , [ [] , [] , [] , [] ] ], [1, 'Human', [2-1,2-2]], [2, 'Computer', []]]).

/*
    The `value/3` predicate determines the value of the game state for the Current player.
    The actual computation of the `Value` is handled by the `value_aux/2` predicate,
    which calculates the value of the game state based on multiple factors (e.g., scores, pieces, strengths, and valid moves). 
    The predicate is a wrapper, focusing on associating the value with the specific player in the game state,
    the actual computation of `Value` is performed by the `value/3` predicate.
*/
value(GameState, Player, Value):-
    [_Board, Player, _Pnext] = GameState,
    value_aux(GameState, Value).

/*
    The `win_example/0` and the `draw_example/0` predicates start a game but instead of the initial empty board, an advanced board is used.
    They are used to show the end of the game. In 'win_example/0', the user needs to advance the piece 1 forward, and then move the piece 4
    forward. The specific state doesn't allow the player 2 to stop the player 1 from winning.
    In 'draw_example/0', the user needs to advance the piece 3 forward. In the specific state introduced, the player 2 cannot move any piece,
    inducing a draw.
*/
win_example:-
game_cycle([[ [ [] , [] , [1-1] , [1-4, 1-2] ] , [ [] , [2-5,2-4,2-3,2-2,2-1] , [] , [] ] ], [1, 'Human', []], [2, 'Computer', 2, []]]), !.

draw_example:-
game_cycle([[ [ [] , [1-3] , [] , [2-5,2-4,2-3,1-2,1-1] ] , [ [] , [] , [] , [1-5,1-4] ] ], [1, 'Human', []], [2, 'Computer', 2, [2-2,2-1]]]), !.
