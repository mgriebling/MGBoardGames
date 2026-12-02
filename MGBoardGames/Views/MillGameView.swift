//
//  ReversiGameView.swift
//  MGBoardGames
//
//  Created by Michael Griebling on 06.11.2026.
//

import SwiftUI

struct MillGameView: View {
	let game: MillGame
	let boardWidth: CGFloat
	let showMoves: Bool

	var body: some View {
		VStack {
			Spacer(minLength: 0)
			SquareBoardView(board: game.board, lightColor: .clear,
							darkColor: .clear, boardColor: .clear,
							lineColor: .clear, doTap: game.handleTap) { piece, position, _ in
				pieceView(piece: piece, position: position)
			}
			.background(MillView(width: boardWidth))
			.blur(radius: game.gameIsOver ? 3 : 0)
			Spacer(minLength: 0)
		}
	}
	
	@ViewBuilder
	func MillView(width: CGFloat) -> some View {
		// let goSize = game.columns == 19
		let increment = 2 * width / CGFloat(game.columns+1)
		let thickness = 1.0
		let dotSize = 12.0
		let dotSpacing = increment/2
		let dotStart = (width/2)-increment*1.5
		let lineLength = width-CGFloat(2*increment)
		let halfField = width/2
		let lineColor = Color.black
		let radius = 10.0
		
		Rectangle().fill(Color.backColour)
			.clipShape(RoundedRectangle(cornerRadius: radius))
		
		// draw decreasing sized squares
		ForEach(1...3, id:\.self) { col in
			let col = CGFloat(col)
			Rectangle()
				.stroke(lineWidth: thickness)
				.frame(width: increment*col, height: increment*col)
				.position(x: halfField, y: halfField)
		}
		
		// draw horizontal lines
		ForEach([-1, 1], id:\.self) { col in
			Rectangle()
				.foregroundStyle(lineColor)
				.frame(width: increment, height: thickness)
				.position(x: halfField-increment*CGFloat(col), y: halfField)
		}
		
		// draw vertical lines
		ForEach([-1, 1], id:\.self) { col in
			Rectangle()
				.foregroundStyle(lineColor)
				.frame(width: thickness, height: increment)
				.position(x: halfField, y: halfField-increment*CGFloat(col))
		}
		
		// draw dots at intersection points
		
		ForEach(0...game.columns, id: \.self) { vdot in
			ForEach(0...game.rows, id: \.self) { dot in
				if !(vdot == dot && dot == 3) {
					let vinv = game.rows - vdot
					if dot == 3 || vdot == 3 || vdot == dot || vinv == dot {
						Circle()
							.stroke(lineWidth: thickness)
							.foregroundStyle(lineColor)
							.frame(width: dotSize, height: dotSize)
							.position(x: dotStart + CGFloat(dot)*dotSpacing,
									  y: dotStart + CGFloat(vdot)*dotSpacing)
						Circle()
							.foregroundStyle(.backColour)
							.frame(width: dotSize, height: dotSize)
							.position(x: dotStart + CGFloat(dot)*dotSpacing,
									  y: dotStart + CGFloat(vdot)*dotSpacing)
//							.overlay {
//								Text("\(vdot),\(dot)")
//									.font(.system(size: 7))
//									.position(x: dotStart + CGFloat(dot)*dotSpacing,
//											  y: dotStart + CGFloat(vdot)*dotSpacing)
//							}
					}
				}
			}
		}
	}
	
	@ViewBuilder
	func pieceView(piece: MillPieces, position: Position) -> some View {
		Group {
			if piece == MillPieces.empty {
				if showMoves && game.isValidMove(to: position, for: game.activePlayer) {
					Image(systemName: "checkmark.circle")
						.foregroundColor(game.activeColor == .white ? Color.white : .black)
						.opacity(0.5)
				} else {
					Image(piece.image)
				}
			} else {
				Image(piece.image)
			}
		}
		.shadow(color: .black.opacity(0.5), radius: 2, x:2, y:2)
	}
}

#Preview {
	let game = MillGame()
	MillGameView(game: game, boardWidth: 402, showMoves: false)
}
