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
        allocated_functions: ["SF-READ", "SF-START", "SF-APPLY", "SF-HOLD", "SF-DRAW", "SF-REPORT"]
        port in "stdin" {}
        port out "stdout" {}
    }
    function "Enter moves" {
        id: "SF-PLAY"
        description: "Type a move when prompted, given the board and the refusals shown"
        port in "board"
        port in "message"
        port in "prompt"
        port out "input"
    }
    function "Read an input" {
        id: "SF-READ"
        description: "Prompt the player for a line of text, turn it into a move, refuse it when it is not in the move notation, and end the application when there is no more input"
        port in "input"
        port out "prompt"
        port out "move"
        port out "refusal"
    }
    function "Provide the start position" {
        id: "SF-START"
        description: "Give the standard chess initial position when a game starts"
        port out "position"
    }
    function "Apply a move" {
        id: "SF-APPLY"
        description: "Put the piece of the source cell on the destination cell, in place of any occupant, or refuse the move when the source cell is empty or is the destination"
        port in "move"
        port in "position"
        port out "new position"
        port out "refusal"
    }
    function "Hold the position" {
        id: "SF-HOLD"
        description: "Keep the piece standing on each cell between two moves"
        port in "start position"
        port in "new position"
        port out "position"
    }
    function "Draw the board" {
        id: "SF-DRAW"
        description: "Turn a position into text: a semi-graphic board with its coordinates, and pieces as FEN letters"
        port in "position"
        port out "board"
    }
    function "Report a refusal" {
        id: "SF-REPORT"
        description: "Tell the player why an input was refused"
        port in "refusal"
        port out "message"
    }
    actor "Player" {
        id: "SA-PLAYER"
        description: "Anyone playing, through the one terminal the application runs in"
        allocated_functions: ["SF-PLAY"]
        port out "entry"
        port in "screen"
    }
    component_exchange "Standard input" { id: "CE-STDIN" from_port: "SA-PLAYER.entry" to_port: "SYS-GAME-UI.stdin" }
    component_exchange "Standard output" { id: "CE-STDOUT" from_port: "SYS-GAME-UI.stdout" to_port: "SA-PLAYER.screen" }
    functional_exchange "Input line" { id: "FE-INPUT" from: "SF-PLAY.input" to: "SF-READ.input" }
    functional_exchange "Prompt" { id: "FE-PROMPT" from: "SF-READ.prompt" to: "SF-PLAY.prompt" }
    functional_exchange "Move" { id: "FE-MOVE" from: "SF-READ.move" to: "SF-APPLY.move" }
    functional_exchange "Input refusal" { id: "FE-BAD-INPUT" from: "SF-READ.refusal" to: "SF-REPORT.refusal" }
    functional_exchange "Move refusal" { id: "FE-BAD-MOVE" from: "SF-APPLY.refusal" to: "SF-REPORT.refusal" }
    functional_exchange "Start position" { id: "FE-START" from: "SF-START.position" to: "SF-HOLD.start position" }
    functional_exchange "Position before the move" { id: "FE-BEFORE" from: "SF-HOLD.position" to: "SF-APPLY.position" }
    functional_exchange "Position after the move" { id: "FE-AFTER" from: "SF-APPLY.new position" to: "SF-HOLD.new position" }
    functional_exchange "Position to show" { id: "FE-SHOWN" from: "SF-HOLD.position" to: "SF-DRAW.position" }
    functional_exchange "Board" { id: "FE-BOARD" from: "SF-DRAW.board" to: "SF-PLAY.board" }
    functional_exchange "Refusal message" { id: "FE-MESSAGE" from: "SF-REPORT.message" to: "SF-PLAY.message" }
    functional_chain "Start a game" {
        id: "FC-START"
        involves: ["SF-START", "FE-START", "SF-HOLD", "FE-SHOWN", "SF-DRAW", "FE-BOARD", "SF-PLAY"]
        capability: "CAP-PLAY"
    }
    functional_chain "Move a piece" {
        id: "FC-TURN"
        involves: ["SF-PLAY", "FE-INPUT", "SF-READ", "FE-MOVE", "SF-APPLY", "FE-AFTER", "SF-HOLD", "FE-SHOWN", "SF-DRAW"]
        capability: "CAP-TURN"
    }
    functional_chain "Refuse a malformed input" {
        id: "FC-BAD-INPUT"
        involves: ["SF-PLAY", "FE-INPUT", "SF-READ", "FE-BAD-INPUT", "SF-REPORT"]
        capability: "CAP-TURN"
    }
    functional_chain "Refuse an impossible move" {
        id: "FC-BAD-MOVE"
        involves: ["SF-PLAY", "FE-INPUT", "SF-READ", "FE-MOVE", "SF-APPLY", "FE-BAD-MOVE", "SF-REPORT"]
        capability: "CAP-TURN"
    }
    capability "Let a player move a piece" {
        id: "CAP-TURN"
        description: "Take one input, and show either the resulting position or why the input is refused"
        precondition: "The current position is displayed"
        postcondition: "The position after the move is displayed, or the position is unchanged and the refusal is reported"
        realizes: "OC-TURN"
        involves: ["SA-PLAYER", "SYS-GAME-UI", "SF-PLAY", "SF-READ", "SF-APPLY", "SF-HOLD", "SF-DRAW", "SF-REPORT", "FC-TURN", "FC-BAD-INPUT", "FC-BAD-MOVE"]
    }
    capability "Let players play a game" {
        id: "CAP-PLAY"
        description: "Show the start position, then take moves until the input ends"
        precondition: "The application is started in a terminal"
        postcondition: "The application has terminated"
        realizes: "OC-PLAY"
        includes: ["CAP-TURN"]
        involves: ["SA-PLAYER", "SYS-GAME-UI", "SF-START", "SF-HOLD", "SF-DRAW", "SF-PLAY", "SF-READ", "FC-START"]
    }
}
trace "SA-PLAYER" realizes "OA-PLAYER" {}
trace "SYS-GAME-UI" realizes "OE-GAME" {}
trace "SF-PLAY" realizes "OAC-MOVE" {}
trace "SF-READ" realizes "OAC-MOVE" {}
trace "SF-APPLY" realizes "OAC-MOVE" {}
trace "SF-START" realizes "OAC-START" {}
trace "SF-HOLD" realizes "OAC-HOLD" {}
trace "SF-DRAW" realizes "OAC-HOLD" {}
trace "SF-START" satisfies "REQ-START" { relation: "satisfies" }
trace "SF-APPLY" satisfies "REQ-MOVE" { relation: "satisfies" }
trace "SF-APPLY" satisfies "REQ-CAPTURE" { relation: "satisfies" }
trace "SYS-GAME-UI" satisfies "REQ-STDIO" { relation: "satisfies" }
trace "SF-READ" satisfies "REQ-NOTATION" { relation: "satisfies" }
trace "SF-READ" satisfies "REQ-PROMPT" { relation: "satisfies" }
trace "SF-DRAW" satisfies "REQ-DISPLAY" { relation: "satisfies" }
trace "SF-DRAW" satisfies "REQ-BOARD" { relation: "satisfies" }
trace "SF-DRAW" satisfies "REQ-COORDINATES" { relation: "satisfies" }
trace "SF-DRAW" satisfies "REQ-PIECES" { relation: "satisfies" }
trace "SF-READ" satisfies "REQ-REJECT" { relation: "satisfies" }
trace "SF-APPLY" satisfies "REQ-REJECT" { relation: "satisfies" }
trace "SF-REPORT" satisfies "REQ-REJECT" { relation: "satisfies" }
trace "SF-READ" satisfies "REQ-END" { relation: "satisfies" }
trace "SYS-GAME-UI" satisfies "REQ-GUI" { relation: "satisfies" }
trace "CE-STDIN" allocates "FE-INPUT" {}
trace "CE-STDOUT" allocates "FE-PROMPT" {}
trace "CE-STDOUT" allocates "FE-BOARD" {}
trace "CE-STDOUT" allocates "FE-MESSAGE" {}

logical_architecture "Game and text interface" {
    component "Player" {
        id: "LC-PLAYER"
        description: "Anyone playing, through the one terminal the application runs in"
        actor: true
        port out "entry"
        port in "screen"
        function "Enter moves" {
            id: "LF-PLAY"
            description: "Type a move when prompted, given the board and the refusals shown"
            realizes: "SF-PLAY"
            port in "board"
            port in "message"
            port in "prompt"
            port out "input"
        }
    }
    component "Text interface" {
        id: "LC-TEXT"
        description: "All that is specific to playing in a terminal: move notation, prompt, drawing and messages. It leads the exchange with the game, and could be replaced by a graphical interface"
        port in "stdin"
        port out "stdout"
        port out "moves"
        port in "positions"
        port in "refusals"
        function "Read an input" {
            id: "LF-READ"
            description: "Prompt the player for a line of text, turn it into a move, refuse it when it is not in the move notation, and end the application when there is no more input"
            realizes: "SF-READ"
            port in "input"
            port out "prompt"
            port out "move"
            port out "refusal"
        }
        function "Draw the board" {
            id: "LF-DRAW"
            description: "Turn a position into text: a semi-graphic board with its coordinates, and pieces as FEN letters"
            realizes: "SF-DRAW"
            port in "position"
            port out "board"
        }
        function "Report a refusal" {
            id: "LF-REPORT"
            description: "Tell the player why an input was refused, whether by the text interface or by the game"
            realizes: "SF-REPORT"
            port in "refusal"
            port out "message"
        }
    }
    component "Game" {
        id: "LC-GAME"
        description: "The position and what a move does to it. It knows neither text nor any user interface"
        port in "moves"
        port out "positions"
        port out "refusals"
        function "Provide the start position" {
            id: "LF-START"
            description: "Give the standard chess initial position when a game starts"
            realizes: "SF-START"
            port out "position"
        }
        function "Hold the position" {
            id: "LF-HOLD"
            description: "Keep the piece standing on each cell between two moves"
            realizes: "SF-HOLD"
            port in "start position"
            port in "new position"
            port out "position"
        }
        function "Apply a move" {
            id: "LF-APPLY"
            description: "Put the piece of the source cell on the destination cell, in place of any occupant, or refuse the move when a cell is out of the board, or when the source cell is empty or is the destination"
            realizes: "SF-APPLY"
            port in "move"
            port in "position"
            port out "new position"
            port out "refusal"
        }
    }

    functional_exchange "Input line" { id: "LFE-INPUT" from: "LF-PLAY.input" to: "LF-READ.input" }
    functional_exchange "Prompt" { id: "LFE-PROMPT" from: "LF-READ.prompt" to: "LF-PLAY.prompt" }
    functional_exchange "Move" { id: "LFE-MOVE" from: "LF-READ.move" to: "LF-APPLY.move" }
    functional_exchange "Input refusal" { id: "LFE-BAD-INPUT" from: "LF-READ.refusal" to: "LF-REPORT.refusal" }
    functional_exchange "Move refusal" { id: "LFE-BAD-MOVE" from: "LF-APPLY.refusal" to: "LF-REPORT.refusal" }
    functional_exchange "Start position" { id: "LFE-START" from: "LF-START.position" to: "LF-HOLD.start position" }
    functional_exchange "Position before the move" { id: "LFE-BEFORE" from: "LF-HOLD.position" to: "LF-APPLY.position" }
    functional_exchange "Position after the move" { id: "LFE-AFTER" from: "LF-APPLY.new position" to: "LF-HOLD.new position" }
    functional_exchange "Position to show" { id: "LFE-SHOWN" from: "LF-HOLD.position" to: "LF-DRAW.position" }
    functional_exchange "Board" { id: "LFE-BOARD" from: "LF-DRAW.board" to: "LF-PLAY.board" }
    functional_exchange "Refusal message" { id: "LFE-MESSAGE" from: "LF-REPORT.message" to: "LF-PLAY.message" }

    component_exchange "Standard input" { id: "LCE-STDIN" from_port: "LC-PLAYER.entry" to_port: "LC-TEXT.stdin" }
    component_exchange "Standard output" { id: "LCE-STDOUT" from_port: "LC-TEXT.stdout" to_port: "LC-PLAYER.screen" }
    component_exchange "Moves" { id: "LCE-MOVES" from_port: "LC-TEXT.moves" to_port: "LC-GAME.moves" description: "A source cell and a destination cell, not text" }
    component_exchange "Positions" { id: "LCE-POSITIONS" from_port: "LC-GAME.positions" to_port: "LC-TEXT.positions" description: "Which piece stands on each cell, at the start and after each move" }
    component_exchange "Refusals" { id: "LCE-REFUSALS" from_port: "LC-GAME.refusals" to_port: "LC-TEXT.refusals" description: "Why the game did not apply a move: cell out of the board, same source and destination, or empty source cell" }

    interface "Game access" {
        id: "IF-GAME"
        from: "LC-GAME"
        to: "LC-TEXT"
        description: "All a user interface needs from the game: start one, get its position, and ask for a move, which is either applied or refused. A graphical interface would use the same one"
    }

    capability_realization "Take a move and show its outcome" {
        id: "CR-TURN"
        description: "The text interface reads a move, the game applies or refuses it, and the text interface shows the outcome"
        precondition: "The current position is displayed"
        postcondition: "The position after the move is displayed, or the position is unchanged and the refusal is reported"
        realizes: "CAP-TURN"
        involves: ["LC-PLAYER", "LC-TEXT", "LC-GAME"]
    }
    capability_realization "Run a game" {
        id: "CR-PLAY"
        description: "The text interface shows the start position of the game, then takes moves until the input ends"
        precondition: "The application is started in a terminal"
        postcondition: "The application has terminated"
        realizes: "CAP-PLAY"
        includes: ["CR-TURN"]
        involves: ["LC-PLAYER", "LC-TEXT", "LC-GAME"]
    }
}

scenario "A move, then a refusal" {
    id: "SC-TURN"
    capability: "CR-TURN"
    participants: ["LC-PLAYER", "LC-TEXT", "LC-GAME"]
    message "LC-TEXT" -> "LC-PLAYER" "prompt" { exchange: "LCE-STDOUT" }
    message "LC-PLAYER" -> "LC-TEXT" "e2e4" { exchange: "LCE-STDIN" }
    message "LC-TEXT" -> "LC-GAME" "move from e2 to e4" { exchange: "LCE-MOVES" }
    message "LC-GAME" -> "LC-TEXT" "new position" { exchange: "LCE-POSITIONS" }
    message "LC-TEXT" -> "LC-PLAYER" "board" { exchange: "LCE-STDOUT" }
    message "LC-TEXT" -> "LC-PLAYER" "prompt again" { exchange: "LCE-STDOUT" }
    message "LC-PLAYER" -> "LC-TEXT" "e2e4 again" { exchange: "LCE-STDIN" }
    message "LC-TEXT" -> "LC-GAME" "move from the now empty e2" { exchange: "LCE-MOVES" }
    message "LC-GAME" -> "LC-TEXT" "refusal: e2 is empty" { exchange: "LCE-REFUSALS" }
    message "LC-TEXT" -> "LC-PLAYER" "message" { exchange: "LCE-STDOUT" }
    kind: "DATA_FLOW"
}
trace "LC-PLAYER" realizes "SA-PLAYER" {}
trace "LC-TEXT" realizes "SYS-GAME-UI" {}
trace "LC-GAME" realizes "SYS-GAME-UI" {}
trace "LCE-STDIN" realizes "CE-STDIN" {}
trace "LCE-STDOUT" realizes "CE-STDOUT" {}
trace "LCE-STDIN" allocates "LFE-INPUT" {}
trace "LCE-STDOUT" allocates "LFE-PROMPT" {}
trace "LCE-STDOUT" allocates "LFE-BOARD" {}
trace "LCE-STDOUT" allocates "LFE-MESSAGE" {}
trace "LCE-MOVES" allocates "LFE-MOVE" {}
trace "LCE-POSITIONS" allocates "LFE-SHOWN" {}
trace "LCE-REFUSALS" allocates "LFE-BAD-MOVE" {}
trace "LC-TEXT" satisfies "REQ-STDIO" { relation: "satisfies" }
trace "LC-GAME" satisfies "REQ-GUI" { relation: "satisfies" }

physical_architecture "Python program in a terminal" {
    node "Computer" {
        id: "PN-COMPUTER"
        description: "The computer the players share. It has Python 3.13 or later and the game_ui package installed"
    }
    node "Terminal" {
        id: "PN-TERMINAL"
        description: "Shows UTF-8 text in a fixed-width font, and sends the lines typed by the players"
    }
    node "Python interpreter" {
        id: "PN-PYTHON"
        description: "The process started by the game-ui command, an entry point declared in pyproject.toml as game_ui.text:main. It needs nothing beyond the standard library"
        behavior_component "game_ui.text" {
            id: "PB-TEXT"
            description: "The module of the text interface. Its main() function is the entry point. It sets standard input and output to UTF-8 whatever the locale, replacing undecodable bytes so that their line is refused, then creates a Game and draws its board. Until the input ends, it has a move read and applied, then draws the board, or reports the refusal. When the input ends, it ends the line of the last prompt. Ctrl-C also ends it, without a traceback and with exit status 130"
            rationale: "UTF-8 support is simply assumed, hence no regard for the locale"
            allocated_component: "LC-TEXT"
            port in "stdin"
            port out "stdout"
            port out "move"
            port in "position"
            port in "refusal"
            function "Read an input" {
                id: "PF-READ"
                description: "Print the prompt '> ' without a line end, at once and whether or not a terminal is connected, then read one input line and parse it, less the white space around it, into two cells, or refuse it"
                realizes: "LF-READ"
                port in "input"
                port out "prompt"
                port out "move"
            }
            function "Draw the board" {
                id: "PF-DRAW"
                description: "Build the text of the board from a position, and print it"
                realizes: "LF-DRAW"
                port in "position"
                port out "board"
            }
            function "Report a refusal" {
                id: "PF-REPORT"
                description: "Print why an input was refused, by the parsing or by the game. The wording belongs here, the game only gives a reason"
                realizes: "LF-REPORT"
                port in "refusal"
                port out "message"
            }
        }
        behavior_component "game_ui.game" {
            id: "PB-GAME"
            description: "The module of the game, with a Game class which realizes the Game access interface. It neither imports a user interface nor does any input or output. A cell position is a (column, row) pair of numbers from 0 to 7, a1 being (0, 0), and a piece is a type and a color, both members of enumerations, not text"
            allocated_component: "LC-GAME"
            port in "move"
            port out "position"
            port out "refusal"
            function "Provide the start position" {
                id: "PF-START"
                description: "Creating a Game sets its position to the standard chess initial one"
                realizes: "LF-START"
            }
            function "Hold the position" {
                id: "PF-HOLD"
                description: "The position of a Game, which others can only change through a move: a method gives the piece standing at a cell position, if any"
                realizes: "LF-HOLD"
                port out "position"
            }
            function "Apply a move" {
                id: "PF-APPLY"
                description: "The method of Game which takes a source and a destination cell and updates the position, or leaves it unchanged and raises an exception. The exception carries a reason, member of an enumeration, which is the first to apply of: cell out of the board, same source and destination, empty source cell"
                realizes: "LF-APPLY"
                port in "move"
                port out "refusal"
            }
        }
    }
    node "Player" {
        id: "PN-PLAYER"
        description: "Anyone playing, at the keyboard and screen of the computer"
        actor: true
        behavior_component "Player at the terminal" {
            id: "PB-PLAYER"
            description: "What the player does with the program"
            allocated_component: "LC-PLAYER"
            port out "entry"
            port in "screen"
            function "Enter moves" {
                id: "PF-PLAY"
                description: "Type a move when prompted, given the board and the refusals shown"
                realizes: "LF-PLAY"
                port in "board"
                port in "message"
                port in "prompt"
                port out "input"
            }
        }
    }

    functional_exchange "Input line" { id: "PFE-INPUT" from: "PF-PLAY.input" to: "PF-READ.input" }
    functional_exchange "Prompt" { id: "PFE-PROMPT" from: "PF-READ.prompt" to: "PF-PLAY.prompt" }
    functional_exchange "Move" { id: "PFE-MOVE" from: "PF-READ.move" to: "PF-APPLY.move" }
    functional_exchange "Move refusal" { id: "PFE-BAD-MOVE" from: "PF-APPLY.refusal" to: "PF-REPORT.refusal" }
    functional_exchange "Position to show" { id: "PFE-SHOWN" from: "PF-HOLD.position" to: "PF-DRAW.position" }
    functional_exchange "Board" { id: "PFE-BOARD" from: "PF-DRAW.board" to: "PF-PLAY.board" }
    functional_exchange "Refusal message" { id: "PFE-MESSAGE" from: "PF-REPORT.message" to: "PF-PLAY.message" }

    physical_link "Keyboard and screen" { id: "PL-USER" from: "PN-PLAYER" to: "PN-TERMINAL" }
    physical_link "Standard streams" { id: "PL-STDIO" from: "PN-TERMINAL" to: "PN-PYTHON" protocol: "UTF-8 text lines" }
    physical_path "Player to program" { id: "PP-STDIO" involves: ["PL-USER", "PL-STDIO"] }

    physical_exchange "Standard input" { id: "PCE-STDIN" from: "PB-PLAYER.entry" to: "PB-TEXT.stdin" }
    physical_exchange "Standard output" { id: "PCE-STDOUT" from: "PB-TEXT.stdout" to: "PB-PLAYER.screen" }
    physical_exchange "Move call" { id: "PCE-MOVE" from: "PB-TEXT.move" to: "PB-GAME.move" description: "Python method call" }
    physical_exchange "Position read" { id: "PCE-POSITION" from: "PB-GAME.position" to: "PB-TEXT.position" description: "Python method call, one per cell" }
    physical_exchange "Refusal raised" { id: "PCE-REFUSAL" from: "PB-GAME.refusal" to: "PB-TEXT.refusal" description: "Python exception carrying the reason" }
}
trace "PP-STDIO" allocates "PCE-STDIN" {}
trace "PP-STDIO" allocates "PCE-STDOUT" {}
trace "PCE-STDIN" allocates "PFE-INPUT" {}
trace "PCE-STDOUT" allocates "PFE-PROMPT" {}
trace "PCE-STDOUT" allocates "PFE-BOARD" {}
trace "PCE-STDOUT" allocates "PFE-MESSAGE" {}
trace "PCE-MOVE" allocates "PFE-MOVE" {}
trace "PCE-POSITION" allocates "PFE-SHOWN" {}
trace "PCE-REFUSAL" allocates "PFE-BAD-MOVE" {}
trace "PCE-STDIN" realizes "LCE-STDIN" {}
trace "PCE-STDOUT" realizes "LCE-STDOUT" {}
trace "PCE-MOVE" realizes "LCE-MOVES" {}
trace "PCE-POSITION" realizes "LCE-POSITIONS" {}
trace "PCE-REFUSAL" realizes "LCE-REFUSALS" {}
trace "PB-TEXT" satisfies "REQ-STDIO" { relation: "satisfies" }
trace "PB-GAME" satisfies "REQ-GUI" { relation: "satisfies" }

enumeration "Color" {
    id: "EN-COLOR"
    description: "The side a piece belongs to. An Enum of game_ui.game"
    values: ["WHITE", "BLACK"]
}

enumeration "PieceType" {
    id: "EN-PIECE-TYPE"
    description: "What a piece is, whatever its color. An Enum of game_ui.game"
    values: ["KING", "QUEEN", "ROOK", "BISHOP", "KNIGHT", "PAWN"]
}

enumeration "RefusalReason" {
    id: "EN-REFUSAL-REASON"
    description: "Why the game refuses a move, the first to apply in this order. An Enum of game_ui.game"
    values: ["OUT_OF_BOARD", "SAME_CELL", "EMPTY_SOURCE"]
}

class "CellPosition" {
    id: "CL-CELL-POSITION"
    description: "Where a cell is on the board: column and row go from 0 to 7, a1 being (0, 0) and h8 (7, 7). A NamedTuple of game_ui.game"
    column: "int"
    row: "int"
}

class "Piece" {
    id: "CL-PIECE"
    description: "A piece, without the cell it stands on. A NamedTuple of game_ui.game"
    type: "PieceType"
    color: "Color"
}

class "Game" {
    id: "CL-GAME"
    description: "A game being played, which holds the position without exposing it as a field. Its operations are EI-GAME, EI-PIECE-AT and EI-MOVE. A class of game_ui.game"
}

class "MoveRefused" {
    id: "CL-MOVE-REFUSED"
    description: "The exception raised when the game refuses a move. An Exception of game_ui.game, without any text for the player"
    reason: "RefusalReason"
}

exchange_item "Game()" {
    id: "EI-GAME"
    description: "Operation of the Game access interface (IF-GAME): start a game, with the standard chess initial position"
    mechanism: "OPERATION"
    elements: ["CL-GAME"]
}

exchange_item "Game.piece_at(position: CellPosition) -> Piece | None" {
    id: "EI-PIECE-AT"
    description: "Operation of the Game access interface (IF-GAME), carried by LCE-POSITIONS: the piece standing at a cell position, or None when the cell is empty. Raises ValueError when the position is out of the board"
    mechanism: "OPERATION"
    elements: ["CL-CELL-POSITION", "CL-PIECE"]
}

exchange_item "Game.move(source: CellPosition, destination: CellPosition) -> None" {
    id: "EI-MOVE"
    description: "Operation of the Game access interface (IF-GAME), carried by LCE-MOVES: move the piece standing at the source to the destination, in place of any occupant. Raises MoveRefused, carried by LCE-REFUSALS, and changes nothing when the move is refused"
    mechanism: "OPERATION"
    elements: ["CL-CELL-POSITION", "CL-MOVE-REFUSED"]
}

exchange_item "Board text" {
    id: "EI-BOARD-TEXT"
    description: "What LCE-STDOUT carries for a position, here the start one:
  ┌───┬───┬───┬───┬───┬───┬───┬───┐
8 │ r │ n │ b │ q │ k │ b │ n │ r │
  ├───┼───┼───┼───┼───┼───┼───┼───┤
7 │ p │ p │ p │ p │ p │ p │ p │ p │
  ├───┼───┼───┼───┼───┼───┼───┼───┤
6 │   │   │   │   │   │   │   │   │
  ├───┼───┼───┼───┼───┼───┼───┼───┤
5 │   │   │   │   │   │   │   │   │
  ├───┼───┼───┼───┼───┼───┼───┼───┤
4 │   │   │   │   │   │   │   │   │
  ├───┼───┼───┼───┼───┼───┼───┼───┤
3 │   │   │   │   │   │   │   │   │
  ├───┼───┼───┼───┼───┼───┼───┼───┤
2 │ P │ P │ P │ P │ P │ P │ P │ P │
  ├───┼───┼───┼───┼───┼───┼───┼───┤
1 │ R │ N │ B │ Q │ K │ B │ N │ R │
  └───┴───┴───┴───┴───┴───┴───┴───┘
    a   b   c   d   e   f   g   h"
    mechanism: "FLOW"
}

exchange_item "Refusal text" {
    id: "EI-REFUSAL-TEXT"
    description: "What LCE-STDOUT carries for a refusal, on a line of its own.
- input not in the move notation: Not a move: type source and destination cells, as in e2e4
- SAME_CELL: Source and destination are the same cell
- EMPTY_SOURCE, for example from e2: No piece on e2
- OUT_OF_BOARD has no text, the move notation having no cell out of the board"
    mechanism: "FLOW"
}

note "Out of scope: standard output closed before the program ends, as in 'game-ui | head -1'. The traceback Python then shows is accepted" {
    id: "NOTE-CLOSED-OUTPUT"
    about: ["PB-TEXT"]
}

note "Packaging: pyproject.toml uses the setuptools build backend, and the game_ui package lives in src/game_ui/" {
    id: "NOTE-PACKAGING"
    about: ["PN-PYTHON"]
}

note "The test cases are run by pytest" {
    id: "NOTE-TESTS"
    about: ["PB-GAME", "PB-TEXT"]
}

test_case "Start position" {
    id: "TC-START"
    description: "The game starts from the standard chess position"
    method: "test"
    verifies: ["REQ-START"]
    procedure: "Create a Game, and call piece_at for each of the 64 cells"
    expected: "The 32 pieces stand on their initial cells, and the other cells are empty"
}

test_case "Any piece to any other cell" {
    id: "TC-MOVE"
    description: "No chess rule restricts the moves"
    method: "test"
    verifies: ["REQ-MOVE"]
    procedure: "In a new Game, move a black piece first, then the same one again, then a white rook over other pieces, then a pawn backwards"
    expected: "Each move is applied: the source is empty, and the piece stands at the destination"
}

test_case "Capture" {
    id: "TC-CAPTURE"
    description: "The occupant of the destination disappears, whatever its color"
    method: "test"
    verifies: ["REQ-CAPTURE"]
    procedure: "In a new Game, move a piece onto one of the other color; in another, onto one of its own color. Compare the 64 cells before and after"
    expected: "Only the source and the destination changed, and the moved piece replaced the occupant"
}

test_case "Moves refused by the game" {
    id: "TC-GAME-REFUSAL"
    description: "The game refuses what is not a move, whatever the user interface"
    method: "test"
    verifies: ["REQ-REJECT"]
    procedure: "In a new Game, call move from and to positions out of the board (negative ones included), from a cell to itself (empty or not), and from an empty cell. Call piece_at out of the board"
    expected: "MoveRefused is raised with the first reason to apply, and no cell changed. piece_at raises ValueError"
}

test_case "Session" {
    id: "TC-SESSION"
    description: "What a player sees from the start to the end of the input"
    method: "test"
    verifies: ["REQ-STDIO", "REQ-PROMPT", "REQ-DISPLAY"]
    procedure: "Run the game-ui command with e2e4, a malformed input and e7e5 on its standard input, a pipe"
    expected: "Standard output holds the start position, a prompt, the position after e2e4, a prompt, a refusal, a prompt, the position after e7e5 and a last prompt, whose line is ended"
}

test_case "Move notation" {
    id: "TC-NOTATION"
    description: "The source comes before the destination, and white space around the move is ignored"
    method: "test"
    verifies: ["REQ-NOTATION"]
    procedure: "Enter a1h8, then h8a1 with spaces and tabs around it and a carriage return at its end"
    expected: "The white rook goes from a1 to h8 in place of the black one, then back to a1"
}

test_case "Board drawing" {
    id: "TC-BOARD"
    description: "The board is drawn as specified, whatever the locale"
    method: "test"
    verifies: ["REQ-BOARD", "REQ-COORDINATES", "REQ-PIECES"]
    procedure: "Run the game-ui command in a UTF-8 locale, then in one which is not"
    expected: "In both cases, standard output starts with the start position drawn as in EI-BOARD-TEXT, encoded in UTF-8"
}

test_case "Refused inputs" {
    id: "TC-INPUT-REFUSAL"
    description: "What is not a move is reported, and changes nothing"
    method: "test"
    verifies: ["REQ-REJECT"]
    procedure: "Enter an empty line, E2E4, e2, e2e9, i2e4, e2 e4, e2e4e5, bytes which are not UTF-8, e2e2 and e3e4, then the move e2e4"
    expected: "Each refused input gives its message of EI-REFUSAL-TEXT without the board, and the board after e2e4 shows no other change"
}

test_case "End of the program" {
    id: "TC-END"
    description: "The program ends with its input, or on Ctrl-C"
    method: "test"
    verifies: ["REQ-END"]
    procedure: "Run the game-ui command with an empty input, then with a last line without a line end. Run it again, and send it SIGINT while it waits for an input"
    expected: "It terminates each time, the last line having been handled. SIGINT gives no traceback, and exit status 130"
}
