//
//  MillGame.swift
//  MGBoardGames
//
//  Created by Mike Griebling on 2026-09-10.
//

import SwiftUI

enum MillPieces: GamePieceEnum {
	case blank, invalid
	case piece(PlayerColor)
	
	var color: PlayerColor? {
		if case .piece(let color) = self { return color	}
		return nil
	}
	var isWhite: Bool { color == .white }
	var isBlack: Bool { color == .black }
	var isEmpty: Bool { self == Self.blank }
	
	var description: String {
		switch self {
			case .invalid:	  	 "🚫"
			case .piece(.black): "⚫️"
			case .piece(.white): "⚪️"
			default:          	 ""
		}
	}
	
	static var error: Self { .invalid }
	static var empty: Self { .blank }
	static var start: PlayerColor { .black }
}

enum MillPositions: CaseIterable {
	case a1, a2, a3  			// first row
	case b1, b2, b3	 			// second row
	case c1, c2, c3	 			// third row
	case d1, d2, d3, d4, d5, d6	// fourth row
	case e1, e2, e3				// fifth row
	case f1, f2, f3				// sixth row
	case g1, g2, g3				// last row
	
	var position: Position {
		switch self {
			case .a1: Position(row: 0, col: 0)
			case .a2: Position(row: 0, col: 3)
			case .a3: Position(row: 0, col: 6)
				
			case .b1: Position(row: 1, col: 1)
			case .b2: Position(row: 1, col: 3)
			case .b3: Position(row: 1, col: 5)
				
			case .c1: Position(row: 2, col: 2)
			case .c2: Position(row: 2, col: 3)
			case .c3: Position(row: 2, col: 4)
				
			case .d1: Position(row: 3, col: 0)
			case .d2: Position(row: 3, col: 1)
			case .d3: Position(row: 3, col: 2)
			case .d4: Position(row: 3, col: 4)
			case .d5: Position(row: 3, col: 5)
			case .d6: Position(row: 3, col: 6)
				
			case .e1: Position(row: 4, col: 2)
			case .e2: Position(row: 4, col: 3)
			case .e3: Position(row: 4, col: 4)
				
			case .f1: Position(row: 5, col: 1)
			case .f2: Position(row: 5, col: 3)
			case .f3: Position(row: 5, col: 5)
				
			case .g1: Position(row: 6, col: 0)
			case .g2: Position(row: 6, col: 3)
			case .g3: Position(row: 6, col: 6)
		}
	}
	
	typealias NF = NavigationFunction
	
	var moves: [NF] {
		switch self {
			case .a1: [NF(col:  3), NF(row: 3)]
			case .a2: [NF(col: -3), NF(col: 3), NF(row: 1)]
			case .a3: [NF(col: -3), NF(row: 3)]
				
			case .b1: [NF(col:  2), NF(row: 2)]
			case .b2: [NF(col: -2), NF(col: 2), NF(row: 1), NF(row: -1)]
			case .b3: [NF(col: -2), NF(row: 2)]
				
			case .c1: [NF(col:  1), NF(row: 1)]
			case .c2: [NF(col: -1), NF(col: 1), NF(row: -1)]
			case .c3: [NF(col: -1), NF(row: 1)]
				
			case .d1: [NF(col:  1), NF(row: 3), NF(row: -3)]
			case .d2: [NF(col: -1), NF(col: 1), NF(row:  2), NF(row: -2)]
			case .d3: [NF(col: -1), NF(row: 1), NF(row: -1)]
			case .d4: [NF(col:  1), NF(row: 1), NF(row: -1)]
			case .d5: [NF(col: -1), NF(col: 1), NF(row:  2), NF(row: -2)]
			case .d6: [NF(col: -1), NF(row: 3), NF(row: -3)]
				
			case .e1: [NF(col:  1), NF(row: -1)]
			case .e2: [NF(col: -1), NF(col:  1), NF(row: 1)]
			case .e3: [NF(col: -1), NF(row: -1)]
				
			case .f1: [NF(col:  2), NF(row: -2)]
			case .f2: [NF(col: -2), NF(col:  2), NF(row: 1), NF(row: -1)]
			case .f3: [NF(col: -2), NF(row: -2)]
				
			case .g1: [NF(col:  3), NF(row: -3)]
			case .g2: [NF(col: -3), NF(col:  3), NF(row: -1)]
			case .g3: [NF(col: -3), NF(row: -3)]
		}
	}
}

struct MillBoard: Board {
	typealias E = MillPieces
	
	let rows = 7
	let columns = 7
	let itemsInARow = 0  // N/A
	
	/// Game board with rows x columns positions
	private(set) var pieces = [E]()
	
	init() {
		clearAll()
	}
	
	mutating func clear(_ position: Position) { self[position] = E.blank }
	
	mutating func clearAll() {
		pieces = Array(repeating: E.empty, count: rows * columns)
	}
	
	func score(_ playerColor: PlayerColor) -> Int {
		pieces.count { $0.color == playerColor }
	}
	
	mutating func set(positions: [Position], to piece: E) {
		positions.forEach { self[$0] = piece }
	}
	
	private func index(from pos: Position) -> Int {
		pos.col + columns * pos.row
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
		// ignore everything else
	}
	
}

@Observable final class MillGame: Game {
	typealias E = MillPieces
	
	let name = "Mills"
	var board: MillBoard
	var activePlayer: Player
	var activeColor: PlayerColor { activePlayer.colour }
	var selectedPiece: Position? = nil
	var isDraw: Bool = false
	
	var player1: Player {
		didSet { if player1.isStarting { activePlayer = player1 } }
	}
	var player2: Player {
		didSet { if player2.isStarting { activePlayer = player2 } }
	}
	
	let errorPiece = MillPieces.invalid
	
	var player1Score: Int { score(for: player1) }
	var player2Score: Int { score(for: player1) }
	
	var gameIsOver: Bool {
		false
	}
	
	let moves: [NavigationFunction] = []
	
	/// Convenience getters
	var rows: Int    { board.rows }
	var columns: Int { board.columns }
	
	init() {
		let player1 = Player(name: "Dummy1", colour: .white)
		self.board = MillBoard()
		self.player1 = player1
		self.player2 = Player(name: "Dummy2", colour: .white)
		self.activePlayer = player1
		setupInitialPieces()
	}
	
	func score(for player: Player) -> Int {
		board.score(player.colour)
	}
	
	func newGame() {
		self.board = MillBoard()
		setupInitialPieces()
	}
	
	func color(for player: Player) -> PlayerColor {
		player.colour
	}
	
	func validMoves(for player: Player) -> [Position] {
		var moves = [Position]()
		for row in 0..<rows {
			for column in 0..<columns {
				if isValidMove(to: Position(row: row, col: column), for: player) {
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
	/// which play results in the highest score. *selectedPiece* board position must be occupied.
	func makeNextMove() {
		guard let selectedPiece else { return }
		let activePiece = self[selectedPiece]
		var bestMove: Position? = nil
		var bestScore = Int.min
		
		// check every possible move, then select the one with the best 'score'
		let moves = validMoves(for: activePlayer)
		for move in moves {
			let nextMove = move
			
			// clone the current board
			var testBoard = board
			testBoard[nextMove] = activePiece
			
			// compute the score (i.e., difference between white and black pieces
			let scoreForMove = testBoard.score(activeColor)
			if scoreForMove > bestScore || bestScore == Int.min {
				bestScore = scoreForMove
				bestMove = nextMove
			}
		}
		
		if let bestMove {
			board[bestMove] = activePiece
			switchTurns()
		}
	}
	
	subscript(_ position: Position) -> E.Enum {
		get { board[position] }
		set { board[position] = newValue }
	}
	
	func isValidMove(to selected: Position, for player: Player) -> Bool {
		guard let selectedPiece else { return false }
		
		// check moves in each direction
		let piece = self[selectedPiece]
		for move in moves {
			let pieceOnMoveSquare = self[selected.inc(move)]
			if pieceOnMoveSquare.isEmpty {
				return true
			} else if pieceOnMoveSquare.color != player.colour {
				// take opponent's piece
				return true
			}
		}
	
		return false
	}

	func setupInitialPieces() {
		// blank board initially
		self[MillPositions.a1.position] = .piece(.black)
		self[MillPositions.g3.position] = .piece(.black)
		self[MillPositions.d3.position] = .piece(.white)
	}
	
	func canPlayerMakeMove(_ state: Player) -> Bool {
		for row in 0..<rows {
			for column in 0..<columns {
				if isValidMove(to: Position(row: row, col: column), for: state) { return true }
			}
		}
		return false
	}
	
	func handleTap(at selected: Position) {
		guard !gameIsOver else { return }
		if selectedPiece == nil, board[selected] != .empty {
			// mark selectedPiece position on the board
			self.selectedPiece = selected
			return
		} else if let _ = selectedPiece, selected == selectedPiece {
			// undo the selection
			self.selectedPiece = nil
			return
		} else if let _ = selectedPiece, board[selected] != .empty {
			// pick another piece
			self.selectedPiece = selected
			return
		}
		if setPiece(selected) {
			saveGame() // all is ok
		} else {
			// invalid move
			let pieceInPlace = board[selected]
			let pieceIsBlank = pieceInPlace == .blank
			board[selected] = .invalid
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
            if let board = try? JSONDecoder().decode(MillBoard.self, from: data) {
				self.board = board
                return
            }
        }
		self.board = MillBoard()
    }
    
	func setPiece(_ selected: Position) -> Bool {
		if isValidMove(to: selected, for: activePlayer) {
			guard let selectedPiece else { return false }
			let activePiece = self[selectedPiece]
			self[selectedPiece] = .empty
			self.selectedPiece = nil
			board[selected] = activePiece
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



