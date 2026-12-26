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

requirements {
    req "REQ-START" "Default start position" {
        description: "A game shall start with the pieces on the standard chess initial position"
        category: "functional"
        priority: High
        verification_method: test
        source: "Developer's brief"
    }
    req "REQ-MOVE" "Move a piece" {
        description: "A player shall be able to move any piece from its cell to any other cell of the board, at any time"
        category: "functional"
        priority: High
        verification_method: test
        source: "Developer's brief"
    }
    req "REQ-CAPTURE" "Replace the occupant" {
        description: "When a piece moves to an occupied cell, the previous occupant shall disappear from the board, whatever its color. A move shall have no other effect on the position"
        category: "functional"
        priority: High
        verification_method: test
        source: "Developer's brief"
    }

    req "REQ-STDIO" "Standard input and output" {
        description: "All players shall interact with the game through the same standard input and standard output"
        category: "interface"
        priority: High
        verification_method: test
        source: "Developer's brief"
    }
    req "REQ-NOTATION" "Source-destination notation" {
        description: "A player shall enter a move on a line of its own, as the source cell followed by the destination cell, each one a lower-case column letter from a to h and a row digit from 1 to 8, as in e2e4. White space around the move shall be ignored"
        category: "interface"
        priority: High
        verification_method: test
        source: "Developer's brief"
    }
    req "REQ-PROMPT" "Prompt for a move" {
        description: "The text interface shall show a prompt whenever it waits for an input"
        category: "interface"
        priority: High
        verification_method: test
        source: "Developer, on the review of the design"
    }
    req "REQ-DISPLAY" "Show the position" {
        description: "The current position shall be displayed at the start of the game and after each move"
        category: "functional"
        priority: High
        verification_method: test
        source: "Operational analysis: the position is visible before and after a turn"
    }
    req "REQ-BOARD" "Semi-graphic board" {
        description: "The text interface shall draw the board with semi-graphic characters encoded in UTF-8: box-drawing lines around the cells, and blanks in the empty ones"
        category: "interface"
        priority: High
        verification_method: test
        source: "Developer's brief"
    }
    req "REQ-COORDINATES" "Board coordinates" {
        description: "The text interface shall show the column letters and the row digits of the move notation along the board, with row 8 on top and column a on the left"
        category: "interface"
        priority: High
        verification_method: test
        source: "Developer, on the review of the requirements"
        rationale: "Players need the coordinates of the cells to enter their moves"
    }
    req "REQ-PIECES" "FEN piece letters" {
        description: "The text interface shall show each piece by its FEN letter: K, Q, R, B, N, P for white, k, q, r, b, n, p for black"
        category: "interface"
        priority: High
        verification_method: test
        source: "Developer's brief"
    }
    req "REQ-REJECT" "Refuse what is not a move" {
        description: "An input line that is empty or otherwise not in the move notation, whose source cell is empty, or whose source and destination are the same cell shall leave the position unchanged and be reported to the player, without displaying the board again"
        category: "functional"
        priority: Medium
        verification_method: test
        source: "Proposed by Claude, accepted by the developer"
        rationale: "The brief defines a move as a piece going to another cell, and does not say what happens to any other input"
    }
    req "REQ-END" "Stop playing" {
        description: "The application shall terminate when its standard input ends"
        category: "functional"
        priority: Medium
        verification_method: test
        source: "Proposed by Claude, accepted by the developer"
        rationale: "The game never ends by itself, so players need a way to stop"
    }

    req "REQ-GUI" "Provision for a GUI" {
        description: "It shall be possible to add a graphical interface without changing the part that holds the position and applies the moves"
        category: "evolution"
        priority: Medium
        verification_method: inspection
        source: "Developer's brief"
    }
}
trace "OC-PLAY" elicits "REQ-START" {}
trace "OC-PLAY" elicits "REQ-STDIO" {}
trace "OC-PLAY" elicits "REQ-END" {}
trace "OC-PLAY" elicits "REQ-GUI" {}
trace "OC-TURN" elicits "REQ-MOVE" {}
trace "OC-TURN" elicits "REQ-CAPTURE" {}
trace "OC-TURN" elicits "REQ-NOTATION" {}
trace "OC-TURN" elicits "REQ-PROMPT" {}
trace "OC-TURN" elicits "REQ-DISPLAY" {}
trace "OC-TURN" elicits "REQ-BOARD" {}
trace "OC-TURN" elicits "REQ-COORDINATES" {}
trace "OC-TURN" elicits "REQ-PIECES" {}
trace "OC-TURN" elicits "REQ-REJECT" {}

system_analysis "Chess application" {
    system_component "Game UI" {
        id: "SYS-GAME-UI"
        description: "The application the requirements are about: it lets players move pieces on a chess board"
    }
}
