//
//  ReversiGame.swift
//  MGReversi
//
//  Created by Mike Griebling on 2021-09-10.
//

import Foundation

enum ReversiPieces: GamePieceEnum  {
	case blank, invalid
	case piece(PlayerColor)
	
	var color: PlayerColor {
		if case .piece(let color) = self {
			return color
		}
		return .black
	}
	var isWhite: Bool { self == .piece(.white) }
	var isBlack: Bool { self == .piece(.black) }
	var isEmpty: Bool { self == .blank }
	
	var description: String {
		switch self {
			case .invalid:	  "🚫"
			case .piece(.black): "⚫️"
			case .piece(.white): "⚪️"
			default:          ""
		}
	}
	
	static var error: Self { .invalid }
	static var empty: Self { .blank }
	static var start: PlayerColor { .black }
}

extension ReversiPieces {
	static func flip(_ x: ReversiPieces) -> ReversiPieces {
		switch x {
			case .piece(.black): .piece(.white)
			case .piece(.white): .piece(.black)
			default: x
		}
	}
}

struct ReversiBoard: Board {
	typealias E = ReversiPieces
	
	let rows = 8
	let columns = 8
	let itemsInARow = 0  // not applicable
	
	/// Game board with rows x columns positions
	private var pieces = [E]()
	
	init() {
		clearAll()
	}
	
	mutating func clear(_ position: Position) { self[position] = E.blank }
	
	mutating func clearAll() {
		pieces = Array(repeating: E.empty, count: rows * columns)
	}
	
	// Movement functions for reversi inspired by SHCReversi demo
	let moves: [NavigationFunction] = [
		NavigationFunction(col:  1), // move right
		NavigationFunction(col: -1), // move left
		NavigationFunction(row: -1), // move up
		NavigationFunction(row:  1), // move down

		NavigationFunction(row:  1, col:  1), // move right down
		NavigationFunction(row: -1, col:  1), // move right up
		NavigationFunction(row:  1, col: -1), // move left down
		NavigationFunction(row: -1, col: -1)  // move left up
	]
	
	// Placement of reversi pieces along with opponent flipping
	mutating func move(to position: Position, for activeColor: E.Enum) {
		self[position] = activeColor
		
		// check the eight playing directions and flip pieces
		for move in moves {
			flipOpponentsPieces(for: position, with: move, to: activeColor)
		}
	}
	
	mutating func flipOpponentsPieces(for position: Position, with move: NavigationFunction, to state: E) {
		// are any pieces surrounded in this direction?
		guard moveSurroundingPieces(for: position, with: move, to: state) else { return }
		
		let opponentsState = ReversiPieces.flip(state)
		var currentState = ReversiPieces.blank
		var pos = position      // need mutability
		repeat {
			// advance to the next cell
			move.move(&pos)
			currentState = self[pos]
			self[pos] = state
		} while pos.col >= 0 && pos.col < columns && pos.row >= 0 && pos.row < rows && currentState == opponentsState
	}
	
	func moveSurroundingPieces(for selected: Position, with move: NavigationFunction, to state: ReversiPieces) -> Bool {
		var pos = selected

		// advances row, column values to next cell
		move.move(&pos)

		// check within the bounds of the board
		var index = 1
		while pos.row >= 0 && pos.row < rows && pos.col >= 0 && pos.col < columns {
			let currentState = self[pos]
			// the cell that is immediate neighbour must be of the opposite colour
			if index == 1 {
				if currentState != E.flip(state) { return false }
			} else {
				if currentState == state { return true }
				
				// if we have reached an empty cell - fail
				if currentState == E.empty { return false }
			}
			
			index += 1
			
			// advance to the next cell
			move.move(&pos)
		}
		return false
	}
	
	func isValidMove(to selected: Position, for player: PlayerColor) -> Bool {
		guard self[selected] == .blank else { return false }
		
		// check moves in each direction
		let playerPiece = player == .white ? E.piece(.white) : E.piece(.black)
		for move in moves {
			if moveSurroundingPieces(for: selected, with: move, to: playerPiece) { return true }
		}
		return false
	}
	
	func num_valid_moves(_ self: PlayerColor) -> Int {
		var count = 0
		for i in 0..<8 {
			for j in 0..<8 {
				let pos = Position(row: i, col: j)
				if isValidMove(to: pos, for: self) { count += 1 }
			}
		}
		return count
	}
	
	/*
	 * Assuming my_color stores your color and opp_color stores opponent's color
	 * '-' indicates an empty square on the board
	 * 'b' indicates a black tile and 'w' indicates a white tile on the board
	 */
	func dynamic_heuristic_evaluation_function(_ my_color: PlayerColor) -> Double  {
		var my_tiles = 0, opp_tiles = 0
		var my_front_tiles = 0, opp_front_tiles = 0
		var x, y: Int
		var p = 0.0, c = 0.0, l = 0.0, m = 0.0, f = 0.0, d = 0
		
		let X1 = [-1, -1, 0, 1, 1, 1, 0, -1]
		let Y1 = [0, 1, 1, 1, 0, -1, -1, -1]
		let V = [
			[20, -3, 11, 8, 8, 11, -3, 20],
			[-3, -7, -4, 1, 1, -4, -7, -3],
			[11, -4, 2, 2, 2, 2, -4, 11],
			[8, 1, 2, -3, -3, 2, 1, 8],
			[8, 1, 2, -3, -3, 2, 1, 8],
			[11, -4, 2, 2, 2, 2, -4, 11],
			[-3, -7, -4, 1, 1, -4, -7, -3],
			[20, -3, 11, 8, 8, 11, -3, 20]
		]

		// Piece difference, frontier disks and disk squares
		let opp_color = my_color == .black ? PlayerColor.white : .black
		for i in 0..<8 {
			for j in 0..<8  {
				if self[i, j].color == my_color {
					d += V[i][j]
					my_tiles += 1
				} else if self[i, j].color == opp_color {
					d -= V[i][j]
					opp_tiles += 1
				}
				if !self[i, j].isEmpty {
					for k in 0..<8  {
						x = i + X1[k]; y = j + Y1[k]
						if x >= 0, x < 8, y >= 0, y < 8, self[x, y].isEmpty {
							if self[i, j].color == my_color { my_front_tiles += 1 }
							else { opp_front_tiles += 1 }
							break
						}
					}
				}
			}
		}
		if my_tiles > opp_tiles {
			p = Double(100 * my_tiles) / Double(my_tiles + opp_tiles)
		} else if my_tiles < opp_tiles {
			p = -Double(100 * opp_tiles) / Double(my_tiles + opp_tiles)
		} else {
			p = 0
		}

		if my_front_tiles > opp_front_tiles {
			f = -Double(100 * my_front_tiles) / Double(my_front_tiles + opp_front_tiles)
		} else if my_front_tiles < opp_front_tiles {
			f = Double(100 * opp_front_tiles) / Double(my_front_tiles + opp_front_tiles)
		} else {
			f = 0
		}

		// Corner occupancy
		my_tiles = 0; opp_tiles = 0
		if self[0, 0].color == my_color { my_tiles += 1 }
		else if self[0, 0].color == opp_color { opp_tiles += 1 }
		if self[0, 7].color == my_color { my_tiles += 1 }
		else if self[0, 7].color == opp_color { opp_tiles += 1 }
		if self[7, 0].color == my_color { my_tiles += 1 }
		else if self[7, 0].color == opp_color { opp_tiles += 1 }
		if self[7, 7].color == my_color { my_tiles += 1 }
		else if self[7, 7].color == opp_color { opp_tiles += 1 }
		c = 25 * Double(my_tiles - opp_tiles)

		// Corner closeness
		my_tiles = 0; opp_tiles = 0
		if self[0, 0].isEmpty {
			if self[0, 1].color == my_color { my_tiles += 1 }
			else if self[0, 1].color == opp_color { opp_tiles += 1 }
			if self[1, 1].color == my_color { my_tiles += 1 }
			else if self[1, 1].color == opp_color { opp_tiles += 1 }
			if self[1, 0].color == my_color { my_tiles += 1 }
			else if self[1, 0].color == opp_color { opp_tiles += 1 }
		}
		if self[0, 7].isEmpty  {
			if self[0, 6].color == my_color { my_tiles += 1 }
			else if self[0, 6].color == opp_color { opp_tiles += 1 }
			if self[1, 6].color == my_color { my_tiles += 1 }
			else if self[1, 6].color == opp_color { opp_tiles += 1 }
			if self[1, 7].color == my_color { my_tiles += 1 }
			else if self[1, 7].color == opp_color { opp_tiles += 1 }
		}
		if self[7, 0].isEmpty {
			if self[7, 1].color == my_color { my_tiles += 1 }
			else if self[7, 1].color == opp_color { opp_tiles += 1 }
			if self[6, 1].color == my_color { my_tiles += 1 }
			else if self[6, 1].color == opp_color { opp_tiles += 1 }
			if self[6, 0].color == my_color { my_tiles += 1 }
			else if self[6, 0].color == opp_color { opp_tiles += 1 }
		}
		if self[7, 7].isEmpty {
			if self[6, 7].color == my_color { my_tiles += 1 }
			else if self[6, 7].color == opp_color { opp_tiles += 1 }
			if self[6, 6].color == my_color { my_tiles += 1 }
			else if self[6, 6].color == opp_color { opp_tiles += 1 }
			if self[7, 6].color == my_color { my_tiles += 1 }
			else if self[7, 6].color == opp_color { opp_tiles += 1 }
		}
		l = -12.5 * Double(my_tiles - opp_tiles)

		// Mobility
		let opponent = my_color == .black ? PlayerColor.white : .black
		my_tiles = num_valid_moves(my_color)
		opp_tiles = num_valid_moves(opponent)
		if my_tiles > opp_tiles {
			m = Double(100 * my_tiles) / Double(my_tiles + opp_tiles)
		} else if my_tiles < opp_tiles {
			m = -Double(100 * opp_tiles) / Double(my_tiles + opp_tiles)
		} else {
			m = 0
		}

		// final weighted score
		let score = (10 * p) + (801.724 * c) + (382.026 * l) + (78.922 * m) + (74.396 * f) + (10 * Double(d))
		return score
	}
	
	func score(_ playerColor: E) -> Int {
		pieces.count { $0 == playerColor }
	}
	
	mutating func set(positions: [Position], to piece: E) {
		positions.forEach { self[$0] = piece }
	}
	
	private func index(from pos: Position) -> Int {
		pos.col + columns * pos.row
	}
	
	subscript(_ row: Int, col: Int) -> E {
		get { self[Position(row: row, col: col)] }
		set { self[Position(row: row, col: col)] = newValue	}
	}
	
	subscript(position: Position) -> E {
		get {
			let index = index(from: position)
			guard index >= 0 && index < pieces.count else { return E.blank }
			return pieces[index]
		}
		set {
			let index = index(from: position)
			guard index >= 0 && index < pieces.count else { return }
			pieces[index] = newValue
		}
	}
	
	enum CodingKeys: String, CodingKey {
		case pieces
		// nothing else
	}
}

@Observable final class ReversiGame: Game {
	typealias E = ReversiPieces
	
	let name = "Reversi"
	var board: ReversiBoard
	var activePlayer: Player
	var activePiece: E.Enum { activeColor == .white ? whitePiece : blackPiece }
	var activeColor: PlayerColor { activePlayer.colour }
	var selectedPiece: Position? = nil
	var isDraw: Bool = false
	
	var player1: Player {
		didSet { if player1.isStarting { activePlayer = player1 } }
	}
	var player2: Player {
		didSet { if player2.isStarting { activePlayer = player2 } }
	}
	
	let errorPiece = ReversiPieces.invalid
	let whitePiece = ReversiPieces.piece(.white)
	let blackPiece = ReversiPieces.piece(.black)
	
	var player1Score: Int { score(for: player1) }
	var player2Score: Int { score(for: player1) }
	
	var gameIsOver: Bool {
		(!canPlayerMakeMove(player1) && !canPlayerMakeMove(player2)) ||
		(player1Score + player2Score == rows * columns) // board is full
	}
	
	/// Convenience getters
	var rows: Int    { board.rows }
	var columns: Int { board.columns }
	
	init() {
		let player1 = Player(name: "Dummy1", colour: .white)
		self.board = ReversiBoard()
		self.player1 = player1
		self.player2 = Player(name: "Dummy2", colour: .white)
		self.activePlayer = player1
		setupInitialPieces()
	}
	
	func score(for player: Player) -> Int {
		board.score(player.colour == .white ? whitePiece : blackPiece)
	}
	
	func newGame() {
		self.board = ReversiBoard()
		setupInitialPieces()
	}
	
	func color(for player: Player) -> PlayerColor {
		player.colour
	}
	
	func isValidMove(to selected: Position, for player: Player) -> Bool {
		board.isValidMove(to: selected, for: player.colour)
	}
	
	func validMoves(for player: Player) -> [Position] {
		var moves = [Position]()
		for row in 0..<rows {
			for column in 0..<columns {
				if board.isValidMove(to: Position(row: row, col: column), for: player.colour) {
					moves.append(Position(row: row, col: column))
				}
			}
		}
		return moves
	}
	
	func switchTurns() {
		let nextPlayerTemp: Player
		if activePlayer.colour == player1.colour {
			nextPlayerTemp = player2
		} else {
			nextPlayerTemp = player1
		}
		
		if canPlayerMakeMove(nextPlayerTemp) { activePlayer = nextPlayerTemp }
	}
	
	/// Simple computer algorithm to decide on the next move.  Check one move ahead and see
	/// which play results in the highest score.
	func makeNextMove() {
		var bestMove: Position? = nil
		var bestScore = Int.min
		
		// check every possible move, then select the one with the best 'score'
		let moves = validMoves(for: activePlayer)
		for move in moves {
			let nextMove = move
			
			// clone the current board
			var testBoard = board
			testBoard.move(to: nextMove, for: activePiece)
			
			// compute the score (i.e., difference between white and black pieces
			let scoreForMove = testBoard.score(activePiece)
			if scoreForMove > bestScore || bestScore == Int.min {
				bestScore = scoreForMove
				bestMove = nextMove
			}
		}
		
		if let bestMove {
			board.move(to: bestMove, for: activePiece)
			switchTurns()
		}
	}
	
	subscript(_ position: Position) -> E.Enum {
		get { board[position] }
		set { board[position] = newValue }
	}

	func setupInitialPieces() {
		// Rule 2: set up the starting pieces with four central squares occupied
		let pos = Position(row: board.rows/2, col: board.columns/2)
	
		board[pos.inc(-1, col: -1)] = whitePiece
		board[pos] = whitePiece
		board[pos.inc(-1)] = blackPiece
		board[pos.inc(col: -1)] = blackPiece
	}
	
	func canPlayerMakeMove(_ state: Player) -> Bool {
		for row in 0..<rows {
			for column in 0..<columns {
				let pos = Position(row: row, col: column)
				if board.isValidMove(to: pos, for: state.colour) { return true }
			}
		}
		return false
	}
	
	func handleTap(at selected: Position) {
		guard !gameIsOver else { return }
		if setPiece(selected) {
			saveGame() // all is ok
		} else {
			let pieceInPlace = board[selected]
			let pieceIsBlank = pieceInPlace == .blank
			board.move(to: selected, for: .invalid)
			Timer.scheduledTimer(withTimeInterval: 2, repeats: false) { _ in
				// clear illegal move square after some time
				if pieceIsBlank {
					self.board.clear(selected)
				} else {
					self.board[selected] = pieceInPlace
				}
			}
		}
	}
    
    // MARK: - Intents
    
    func saveGame() {
        let prefs = UserDefaults.standard
        if let data = try? JSONEncoder().encode(board) {
            prefs.set(data, forKey: name)
        }
    }
    
    func restoreGame() {
        let prefs = UserDefaults.standard
        if let data = prefs.data(forKey: name) {
            if let board = try? JSONDecoder().decode(ReversiBoard.self, from: data) {
				self.board = board
                return
            }
        }
		self.board = ReversiBoard()
    }
    
	func setPiece(_ selected: Position) -> Bool {
		if board.isValidMove(to: selected, for: activeColor) {
			board.move(to: selected, for: activePiece)
			print("Player = \(activePlayer.name)")
			switchTurns()
			print("New Player = \(activePlayer.name)")
			if activePlayer.kind == .computer {
				print("Computer moving...")
                Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { _flipped in
                    self.makeNextMove()
                }
            }
            return true
        }
        return false
    }
}



