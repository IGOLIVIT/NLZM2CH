//
//  MinesweeperGameView.swift
//  NLZM2CH
//

import SwiftUI
import Combine

// MARK: - Cell state

struct MineCell: Identifiable, Equatable {
    let id: String
    let row: Int
    let col: Int
    var isMine: Bool
    var isRevealed: Bool
    var isFlagged: Bool
    var adjacentMines: Int
}

// MARK: - View

struct MinesweeperGameView: View {
    let levelNumber: Int
    let hintsEnabled: Bool
    @ObservedObject var persistence: PersistenceManager
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: MinesweeperVM

    init(levelNumber: Int, hintsEnabled: Bool, persistence: PersistenceManager) {
        self.levelNumber = levelNumber
        self.hintsEnabled = hintsEnabled
        self.persistence = persistence
        let config = MinesweeperLevelConfig.config(forLevel: levelNumber)
        self._viewModel = StateObject(wrappedValue: MinesweeperVM(config: config))
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            ScrollView {
                VStack(spacing: 20) {
                    headerView
                    if hintsEnabled {
                        hintsView
                    } else {
                        gridView
                    }
                }
                .padding(16)
            }

            if viewModel.isGameOver {
                gameOverOverlay
            } else if viewModel.isComplete {
                resultOverlay
            }
        }
        .navigationBarBackButtonHidden(viewModel.isComplete || viewModel.isGameOver)
        .onDisappear(perform: saveIfComplete)
    }

    private var headerView: some View {
        HStack(spacing: 16) {
            Text("FLAGS")
                .font(.caption2.weight(.bold))
                .tracking(1)
                .foregroundColor(AppColors.textSecondary)
            Text("\(viewModel.flagCount)/\(viewModel.config.mineCount)")
                .font(.headline.monospacedDigit())
                .foregroundColor(AppColors.textPrimary)
            Spacer()
            Text("SAFE")
                .font(.caption2.weight(.bold))
                .tracking(1)
                .foregroundColor(AppColors.textSecondary)
            Text("\(viewModel.revealedCount)/\(viewModel.safeCellCount)")
                .font(.headline.monospacedDigit())
                .foregroundColor(AppColors.accentMint)
        }
        .padding(.horizontal, 4)
    }

    private var hintsView: some View {
        let config = MinesweeperLevelConfig.config(forLevel: levelNumber)
        let cellSize = gridCellSize(config: config)
        return VStack(alignment: .leading, spacing: 12) {
            Text("Numbers on the left show mines in each row; numbers on top show mines in each column. Tap to reveal, long-press to flag.")
                .font(.caption)
                .foregroundColor(AppColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Color.clear.frame(width: 24, height: 24)
                ForEach(0..<config.cols, id: \.self) { c in
                    Text("\(viewModel.minesInColumn(c))")
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(AppColors.textSecondary)
                        .frame(width: cellSize, height: 24)
                }
            }
            HStack(alignment: .top, spacing: 4) {
                VStack(spacing: 2) {
                    ForEach(0..<config.rows, id: \.self) { r in
                        Text("\(viewModel.minesInRow(r))")
                            .font(.caption2.monospacedDigit())
                            .foregroundColor(AppColors.textSecondary)
                            .frame(width: 24, height: cellSize)
                    }
                }
                minesweeperGrid(cellSize: cellSize)
            }
            }
        }
        .padding(8)
    }

    private var gridView: some View {
        let config = MinesweeperLevelConfig.config(forLevel: levelNumber)
        let cellSize = gridCellSize(config: config)
        return minesweeperGrid(cellSize: cellSize)
            .padding(8)
    }

    private func gridCellSize(config: MinesweeperLevelConfig) -> CGFloat {
        let maxW = (UIScreen.main.bounds.width - 80) / CGFloat(config.cols)
        let maxH: CGFloat = 44
        return min(44, min(maxW, maxH))
    }

    private func minesweeperGrid(cellSize: CGFloat) -> some View {
        let config = MinesweeperLevelConfig.config(forLevel: levelNumber)
        return VStack(spacing: 2) {
            ForEach(0..<config.rows, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<config.cols, id: \.self) { col in
                        mineCellView(row: row, col: col, size: cellSize)
                    }
                }
            }
        }
    }

    private func mineCellView(row: Int, col: Int, size: CGFloat) -> some View {
        let cell = viewModel.cell(row: row, col: col)
        return cellContent(cell: cell, size: size)
            .contentShape(Rectangle())
            .onTapGesture {
                viewModel.reveal(row: row, col: col)
            }
            .onLongPressGesture(minimumDuration: 0.4) {
                viewModel.toggleFlag(row: row, col: col)
            }
            .disabled(cell?.isRevealed == true || viewModel.isComplete || viewModel.isGameOver)
    }

    @ViewBuilder
    private func cellContent(cell: MineCell?, size: CGFloat) -> some View {
        if let cell = cell {
            cellContentBody(cell: cell, size: size)
        } else {
            Rectangle()
                .fill(AppColors.cardGreen)
                .frame(width: size, height: size)
        }
    }

    private func cellContentBody(cell: MineCell, size: CGFloat) -> some View {
        ZStack {
            if cell.isRevealed {
                if cell.isMine {
                    Rectangle()
                        .fill(AppColors.danger)
                        .overlay(Image(systemName: "circle.fill").font(.system(size: size * 0.4)).foregroundColor(.white.opacity(0.9)))
                        .frame(width: size, height: size)
                } else {
                    Rectangle()
                        .fill(AppColors.backgroundDeep.opacity(0.6))
                        .frame(width: size, height: size)
                    if cell.adjacentMines > 0 {
                        Text("\(cell.adjacentMines)")
                            .font(.system(size: size * 0.55, weight: .bold).monospacedDigit())
                            .foregroundColor(numberColor(cell.adjacentMines))
                    }
                }
            } else {
                Rectangle()
                    .fill(AppColors.cardGreen)
                    .frame(width: size, height: size)
                if cell.isFlagged {
                    Image(systemName: "flag.fill")
                        .font(.system(size: size * 0.45))
                        .foregroundColor(AppColors.accentGold)
                }
            }
            Rectangle()
                .stroke(AppColors.cardStroke.opacity(0.5), lineWidth: 1)
                .frame(width: size, height: size)
        }
        .frame(width: size, height: size)
    }

    private func numberColor(_ n: Int) -> Color {
        switch n {
        case 1: return Color.blue
        case 2: return Color.green
        case 3: return Color.red
        case 4: return Color.purple
        case 5: return Color.orange
        case 6: return Color.cyan
        case 7: return Color.black
        case 8: return Color.gray
        default: return AppColors.textPrimary
        }
    }

    private var gameOverOverlay: some View {
        VStack(spacing: 24) {
            Text("BOOM")
                .font(.title3.weight(.bold))
                .tracking(1.5)
                .foregroundColor(AppColors.danger)
            Text("Hit a mine. Try again.")
                .font(.subheadline)
                .foregroundColor(AppColors.textSecondary)
            Button("Back to levels") {
                dismiss()
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
        .background(AppColors.cardGreen)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(AppColors.danger)
                .frame(width: 6)
                .frame(maxHeight: .infinity)
        }
        .padding(32)
    }

    private var resultOverlay: some View {
        VStack(spacing: 24) {
            Text("CLEARED")
                .font(.title3.weight(.bold))
                .tracking(1.5)
                .foregroundColor(AppColors.accentMint)
            if viewModel.finishTime > 0 {
                Text("\(viewModel.finishTime)s")
                    .font(.headline.monospacedDigit())
                    .foregroundColor(AppColors.textSecondary)
            }
            Button("Back to levels") {
                dismiss()
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
        .background(AppColors.cardGreen)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(AppColors.accentMint)
                .frame(width: 6)
                .frame(maxHeight: .infinity)
        }
        .padding(32)
    }

    private func saveIfComplete() {
        if viewModel.isComplete {
            viewModel.saveResults(persistence: persistence, levelNumber: levelNumber)
        }
    }
}

// MARK: - ViewModel

final class MinesweeperVM: ObservableObject {
    let config: MinesweeperLevelConfig
    @Published private(set) var cells: [[MineCell]] = []
    @Published private(set) var isComplete: Bool = false
    @Published private(set) var isGameOver: Bool = false
    @Published private(set) var finishTime: Int = 0
    @Published private(set) var startTime: Date?

    private var hasPlacedMines = false
    private var firstTapRow: Int?
    private var firstTapCol: Int?

    var safeCellCount: Int { config.rows * config.cols - config.mineCount }
    var revealedCount: Int { cells.flatMap { $0 }.filter(\.isRevealed).count }
    var flagCount: Int { cells.flatMap { $0 }.filter(\.isFlagged).count }

    init(config: MinesweeperLevelConfig) {
        self.config = config
        setupEmptyGrid()
    }

    private func setupEmptyGrid() {
        cells = (0..<config.rows).map { row in
            (0..<config.cols).map { col in
                MineCell(
                    id: "\(row),\(col)",
                    row: row,
                    col: col,
                    isMine: false,
                    isRevealed: false,
                    isFlagged: false,
                    adjacentMines: 0
                )
            }
        }
    }

    func cell(row: Int, col: Int) -> MineCell? {
        guard row >= 0, row < config.rows, col >= 0, col < config.cols else { return nil }
        return cells[row][col]
    }

    func minesInRow(_ row: Int) -> Int {
        guard row >= 0, row < config.rows else { return 0 }
        return (0..<config.cols).reduce(0) { sum, c in
            sum + (cells[row][c].isMine ? 1 : 0)
        }
    }

    func minesInColumn(_ col: Int) -> Int {
        guard col >= 0, col < config.cols else { return 0 }
        return (0..<config.rows).reduce(0) { sum, r in
            sum + (cells[r][col].isMine ? 1 : 0)
        }
    }

    func reveal(row: Int, col: Int) {
        guard row >= 0, row < config.rows, col >= 0, col < config.cols else { return }
        guard !cells[row][col].isRevealed, !cells[row][col].isFlagged else { return }
        guard !isComplete, !isGameOver else { return }

        if !hasPlacedMines {
            placeMines(avoidRow: row, avoidCol: col)
            startTime = Date()
            hasPlacedMines = true
        }

        if cells[row][col].isMine {
            cells[row][col].isRevealed = true
            isGameOver = true
            objectWillChange.send()
            return
        }

        floodReveal(row: row, col: col)
        checkWin()
        objectWillChange.send()
    }

    private func placeMines(avoidRow: Int, avoidCol: Int) {
        var avoid = Set(["\(avoidRow),\(avoidCol)"])
        for dr in -1...1 {
            for dc in -1...1 {
                let r = avoidRow + dr
                let c = avoidCol + dc
                if r >= 0, r < config.rows, c >= 0, c < config.cols {
                    avoid.insert("\(r),\(c)")
                }
            }
        }
        var positions: [(Int, Int)] = []
        for r in 0..<config.rows {
            for c in 0..<config.cols {
                if !avoid.contains("\(r),\(c)") {
                    positions.append((r, c))
                }
            }
        }
        positions.shuffle()
        let minePositions = Set(positions.prefix(config.mineCount).map { "\($0.0),\($0.1)" })
        for r in 0..<config.rows {
            for c in 0..<config.cols {
                cells[r][c].isMine = minePositions.contains("\(r),\(c)")
            }
        }
        for r in 0..<config.rows {
            for c in 0..<config.cols {
                if !cells[r][c].isMine {
                    var count = 0
                    for dr in -1...1 {
                        for dc in -1...1 {
                            let nr = r + dr
                            let nc = c + dc
                            if nr >= 0, nr < config.rows, nc >= 0, nc < config.cols, cells[nr][nc].isMine {
                                count += 1
                            }
                        }
                    }
                    cells[r][c].adjacentMines = count
                }
            }
        }
        objectWillChange.send()
    }

    private func floodReveal(row: Int, col: Int) {
        guard row >= 0, row < config.rows, col >= 0, col < config.cols else { return }
        guard !cells[row][col].isRevealed, !cells[row][col].isMine, !cells[row][col].isFlagged else { return }
        cells[row][col].isRevealed = true
        if cells[row][col].adjacentMines == 0 {
            for dr in -1...1 {
                for dc in -1...1 {
                    floodReveal(row: row + dr, col: col + dc)
                }
            }
        }
    }

    private func checkWin() {
        let revealed = cells.flatMap { $0 }.filter(\.isRevealed).count
        if revealed == safeCellCount {
            isComplete = true
            if let start = startTime {
                finishTime = Int(Date().timeIntervalSince(start))
            }
        }
    }

    func toggleFlag(row: Int, col: Int) {
        guard row >= 0, row < config.rows, col >= 0, col < config.cols else { return }
        guard !cells[row][col].isRevealed, !isComplete, !isGameOver else { return }
        let current = cells[row][col].isFlagged
        let flags = flagCount
        if current {
            cells[row][col].isFlagged = false
        } else if flags < config.mineCount {
            cells[row][col].isFlagged = true
        }
        objectWillChange.send()
    }

    func saveResults(persistence: PersistenceManager, levelNumber: Int) {
        let score = max(0, 10000 - finishTime)
        persistence.setBestScore(gameMode: .minesweeper, levelNumber: levelNumber, score: score)
        persistence.unlockLevel(gameMode: .minesweeper, levelNumber: levelNumber)
        persistence.recordSession(accuracy: 100, streak: 1)
        if levelNumber == 1 { persistence.unlockAchievement(id: "minesweeper_first") }
        if levelNumber == 10 { persistence.unlockAchievement(id: "minesweeper_10") }
        if levelNumber == 30 { persistence.unlockAchievement(id: "minesweeper_master") }
    }
}
