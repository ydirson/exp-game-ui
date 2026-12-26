// game-ui: the minimal means to play chess on a computer.
//
// Design follows Arcadia, layer by layer, each one validated with the
// developer before moving on.

model game_ui {
    name: "Game UI"
    description: "Minimal means to play chess: a board, its initial position, and pieces that move"
    version: "0.1"
    method: "arcadia"
}

operational_analysis "Playing chess" {
    actor "Player" {
        id: "OA-PLAYER"
        description: "Anyone moving pieces. All players act on the game in the same way and are not told apart"
        activity "Move a piece" { id: "OAC-MOVE" description: "Take a piece from its cell to another one, removing any piece that stood there" }
    }
    entity "Chess game" {
        id: "OE-GAME"
        description: "The board and its pieces. It knows nothing of the rules beyond the start position"
        activity "Provide the start position" { id: "OAC-START" description: "Begin with every piece on its standard chess initial cell, without any player action" }
        activity "Hold the position" { id: "OAC-HOLD" description: "Keep each piece on its cell, in sight of the players, until it is moved or captured" }
    }

    operational_capability "Play a game of chess" {
        id: "OC-PLAY"
        description: "Pieces are moved in turn, from the default start position"
        precondition: "Players want to play"
        postcondition: "The players stop playing"
        involves: ["OA-PLAYER", "OE-GAME", "OAC-START", "OAC-HOLD", "OAC-MOVE"]
        includes: ["OC-TURN"]
    }
    operational_capability "Play a turn" {
        id: "OC-TURN"
        description: "A player moves a piece, possibly capturing, and the resulting position is visible"
        precondition: "The position is visible to the players"
        postcondition: "The moved piece stands on its destination cell, alone, and the position is visible to the players"
        involves: ["OA-PLAYER", "OE-GAME", "OP-TURN", "OAC-MOVE", "OAC-HOLD"]
    }

    interaction "Start position" { id: "OI-START" from: "OAC-START" to: "OAC-HOLD" }
    interaction "Current position" { id: "OI-CURRENT" from: "OAC-HOLD" to: "OAC-MOVE" }
    interaction "Piece displacement" { id: "OI-DISPLACEMENT" from: "OAC-MOVE" to: "OAC-HOLD" }

    operational_process "One turn" {
        id: "OP-TURN"
        capability: "OC-TURN"
        involves: ["OAC-MOVE", "OI-DISPLACEMENT", "OAC-HOLD"]
    }
}
