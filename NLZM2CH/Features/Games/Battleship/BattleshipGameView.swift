//
//  BattleshipGameView.swift
//  NLZM2CH
//

import SwiftUI
import Combine

struct BattleshipGameView: View {
    let levelNumber: Int
    let hintsEnabled: Bool
    @ObservedObject var persistence: PersistenceManager
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: BattleshipVM

    init(levelNumber: Int, hintsEnabled: Bool, persistence: PersistenceManager) {
        self.levelNumber = levelNumber
        self.hintsEnabled = hintsEnabled
        self.persistence = persistence
        let config = BattleshipLevelConfig.config(forLevel: levelNumber)
        self._viewModel = StateObject(wrappedValue: BattleshipVM(config: config, hintsEnabled: hintsEnabled))
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            ScrollView {
                VStack(spacing: 20) {
                    HStack(spacing: 16) {
                        Text("SHOTS")
                            .font(.caption2.weight(.bold))
                            .tracking(1)
                            .foregroundColor(AppColors.textSecondary)
                        Text("\(viewModel.shotsCount)")
                            .font(.headline.monospacedDigit())
                            .foregroundColor(AppColors.textPrimary)
                        Spacer()
                        Text("SHIPS")
                            .font(.caption2.weight(.bold))
                            .tracking(1)
                            .foregroundColor(AppColors.textSecondary)
                        Text("\(viewModel.shipsRemaining)/\(viewModel.totalShips)")
                            .font(.headline.monospacedDigit())
                            .foregroundColor(AppColors.accentMint)
                    }
                    .padding(.horizontal, 4)

                    if hintsEnabled {
                        hintsRowColumnView
                    } else {
                        gridView
                    }
                }
                .padding(16)
            }

            if viewModel.isComplete {
                resultOverlay
            }
        }
        .navigationBarBackButtonHidden(!viewModel.isComplete)
        .onDisappear(perform: saveIfComplete)
    }

    private var hintsRowColumnView: some View {
        let config = BattleshipLevelConfig.config(forLevel: levelNumber)
        let cellSize: CGFloat = min(40, (UIScreen.main.bounds.width - 100) / CGFloat(config.cols))
        return VStack(alignment: .leading, spacing: 12) {
            Text("Numbers on the left show ship cells in each row; numbers on top show ship cells in each column. Use them to narrow down where to shoot.")
                .font(.caption)
                .foregroundColor(AppColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Color.clear.frame(width: 24, height: 24)
                ForEach(0..<config.cols, id: \.self) { c in
                    Text("\(viewModel.shipCellsInColumn(c))")
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(AppColors.textSecondary)
                        .frame(width: cellSize, height: 24)
                }
            }
            HStack(alignment: .top, spacing: 4) {
                VStack(spacing: 2) {
                    ForEach(0..<config.rows, id: \.self) { r in
                        Text("\(viewModel.shipCellsInRow(r))")
                            .font(.caption2.monospacedDigit())
                            .foregroundColor(AppColors.textSecondary)
                            .frame(width: 24, height: cellSize)
                    }
                }
                gridViewWithSize(cellSize)
            }
            }
        }
        .padding(8)
    }

    private var gridView: some View {
        let config = BattleshipLevelConfig.config(forLevel: levelNumber)
        let cellSize: CGFloat = min(44, (UIScreen.main.bounds.width - 80) / CGFloat(config.cols))
        return gridViewWithSize(cellSize)
    }

    private func gridViewWithSize(_ cellSize: CGFloat) -> some View {
        let config = BattleshipLevelConfig.config(forLevel: levelNumber)
        return VStack(spacing: 2) {
            ForEach(0..<config.rows, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<config.cols, id: \.self) { col in
                        cellView(row: row, col: col, size: cellSize)
                    }
                }
            }
        }
    }

    private func cellView(row: Int, col: Int, size: CGFloat) -> some View {
        let state = viewModel.cellState(row: row, col: col)
        return Button {
            viewModel.tap(row: row, col: col)
        } label: {
            Rectangle()
                .fill(cellColor(state))
                .overlay(
                    Rectangle()
                        .stroke(AppColors.cardStroke.opacity(0.5), lineWidth: 1)
                )
                .frame(width: size, height: size)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(state != .unknown || viewModel.isComplete)
    }

    private func cellColor(_ state: BattleshipCellState) -> Color {
        switch state {
        case .unknown: return AppColors.cardGreen
        case .miss: return AppColors.textSecondary.opacity(0.4)
        case .hit: return AppColors.accentMint.opacity(0.8)
        case .sunk: return AppColors.danger.opacity(0.7)
        }
    }

    private var resultOverlay: some View {
        VStack(spacing: 24) {
            Text("FLEET DESTROYED")
                .font(.title3.weight(.bold))
                .tracking(1.5)
                .foregroundColor(AppColors.accentMint)
            Text("\(viewModel.shotsCount) shots")
                .font(.headline.monospacedDigit())
                .foregroundColor(AppColors.textSecondary)
            Button("Back to fleet") {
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

enum BattleshipCellState {
    case unknown
    case miss
    case hit
    case sunk
}

final class BattleshipVM: ObservableObject {
    @Published private(set) var grid: [[BattleshipCellState]]
    @Published private(set) var shotsCount: Int = 0
    @Published private(set) var isComplete: Bool = false
    @Published private(set) var shipsRemaining: Int = 0
    @Published private(set) var totalShips: Int = 0

    private let config: BattleshipLevelConfig
    private let hintsEnabled: Bool
    private var ships: [[(Int, Int)]] = []
    private var shipAt: [String: Int] = [:]
    private var sunkShips: Set<Int> = []

    var rows: Int { config.rows }
    var cols: Int { config.cols }

    init(config: BattleshipLevelConfig, hintsEnabled: Bool) {
        self.config = config
        self.hintsEnabled = hintsEnabled
        self.grid = (0..<config.rows).map { _ in (0..<config.cols).map { _ in .unknown } }
        placeShips()
        shipsRemaining = ships.count
        totalShips = ships.count
    }

    func cellState(row: Int, col: Int) -> BattleshipCellState {
        guard row >= 0, row < config.rows, col >= 0, col < config.cols else { return .unknown }
        return grid[row][col]
    }

    func shipCellsInRow(_ row: Int) -> Int {
        ships.flatMap { $0 }.filter { $0.0 == row }.count
    }

    func shipCellsInColumn(_ col: Int) -> Int {
        ships.flatMap { $0 }.filter { $0.1 == col }.count
    }

    func tap(row: Int, col: Int) {
        guard !isComplete, row >= 0, row < config.rows, col >= 0, col < config.cols else { return }
        guard grid[row][col] == .unknown else { return }

        shotsCount += 1
        let key = "\(row),\(col)"
        if let shipIndex = shipAt[key] {
            grid[row][col] = .hit
            let ship = ships[shipIndex]
            let allHit = ship.allSatisfy { grid[$0.0][$0.1] == .hit || grid[$0.0][$0.1] == .sunk }
            if allHit {
                sunkShips.insert(shipIndex)
                for (r, c) in ship {
                    grid[r][c] = .sunk
                }
                shipsRemaining = ships.count - sunkShips.count
                if sunkShips.count == ships.count {
                    isComplete = true
                }
            }
        } else {
            grid[row][col] = .miss
        }
        objectWillChange.send()
    }

    private func placeShips() {
        shipAt.removeAll()
        ships.removeAll()
        var occupied = Set<String>()
        for length in config.shipLengths {
            var placed = false
            for _ in 0..<200 {
                let vertical = Bool.random()
                let r = Int.random(in: 0..<config.rows)
                let c = Int.random(in: 0..<config.cols)
                var cells: [(Int, Int)] = []
                var valid = true
                for i in 0..<length {
                    let rr = vertical ? r + i : r
                    let cc = vertical ? c : c + i
                    if rr >= config.rows || cc >= config.cols { valid = false; break }
                    let k = "\(rr),\(cc)"
                    if occupied.contains(k) { valid = false; break }
                    cells.append((rr, cc))
                }
                if valid {
                    for (rr, cc) in cells { occupied.insert("\(rr),\(cc)") }
                    let idx = ships.count
                    ships.append(cells)
                    for (rr, cc) in cells { shipAt["\(rr),\(cc)"] = idx }
                    placed = true
                    break
                }
            }
            if !placed {
                break
            }
        }
    }

    func saveResults(persistence: PersistenceManager, levelNumber: Int) {
        let score = totalShips * 100 - shotsCount
        persistence.setBestScore(gameMode: .battleship, levelNumber: levelNumber, score: max(0, score))
        persistence.unlockLevel(gameMode: .battleship, levelNumber: levelNumber)
        let accuracy = totalShips > 0 ? Double(totalShips) / Double(shotsCount) * 100 : 0
        persistence.recordSession(accuracy: min(100, accuracy), streak: totalShips)
        if levelNumber == 1 { persistence.unlockAchievement(id: "first_hit") }
        if levelNumber == 10 { persistence.unlockAchievement(id: "all_beginner") }
        if levelNumber == 20 { persistence.unlockAchievement(id: "expert_ready") }
        if levelNumber == 30 { persistence.unlockAchievement(id: "fleet_master") }
        if sunkShips.count == totalShips && shotsCount <= totalShips + (config.rows * config.cols) / 4 {
            persistence.unlockAchievement(id: "efficient_hunter")
        }
    }
}

extension BattleshipCellState: Equatable {}
