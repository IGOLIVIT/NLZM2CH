//
//  GameMode.swift
//  NLZM2CH
//

import Foundation

enum GameMode: String, Codable, CaseIterable, Identifiable {
    case battleship = "battleship"
    case minesweeper = "minesweeper"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .battleship: return "Sea Battle"
        case .minesweeper: return "Minesweeper"
        }
    }

    var shortDescription: String {
        switch self {
        case .battleship: return "Find and sink all ships on the grid"
        case .minesweeper: return "Reveal all safe cells without hitting a mine"
        }
    }

    var iconName: String {
        switch self {
        case .battleship: return "water.waves"
        case .minesweeper: return "circle.grid.3x3.fill"
        }
    }
}

enum Difficulty: String, Codable, CaseIterable, Identifiable {
    case beginner = "beginner"
    case skilled = "skilled"
    case expert = "expert"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .beginner: return "Beginner"
        case .skilled: return "Skilled"
        case .expert: return "Expert"
        }
    }

    var levelRange: ClosedRange<Int> {
        switch self {
        case .beginner: return 1...10
        case .skilled: return 11...20
        case .expert: return 21...30
        }
    }
}

/// Config for one Battleship level: grid size and ship lengths.
/// 30 levels with clear progression: grid grows, more ships, longer ships, more variety.
struct BattleshipLevelConfig {
    let rows: Int
    let cols: Int
    let shipLengths: [Int]

    static func config(forLevel levelNumber: Int) -> BattleshipLevelConfig {
        switch levelNumber {
        // Beginner 1–10: 4×4 → 5×5 → 6×6, 1–4 ships, introduce 2, 3, then 4-length
        case 1: return BattleshipLevelConfig(rows: 4, cols: 4, shipLengths: [2])
        case 2: return BattleshipLevelConfig(rows: 4, cols: 4, shipLengths: [2, 2])
        case 3: return BattleshipLevelConfig(rows: 4, cols: 4, shipLengths: [3])
        case 4: return BattleshipLevelConfig(rows: 4, cols: 4, shipLengths: [2, 3])
        case 5: return BattleshipLevelConfig(rows: 5, cols: 5, shipLengths: [2, 2])
        case 6: return BattleshipLevelConfig(rows: 5, cols: 5, shipLengths: [2, 3])
        case 7: return BattleshipLevelConfig(rows: 5, cols: 5, shipLengths: [3, 3])
        case 8: return BattleshipLevelConfig(rows: 5, cols: 5, shipLengths: [2, 2, 3])
        case 9: return BattleshipLevelConfig(rows: 6, cols: 6, shipLengths: [2, 3, 3])
        case 10: return BattleshipLevelConfig(rows: 6, cols: 6, shipLengths: [2, 2, 3, 3])
        // Skilled 11–20: 6×6 → 7×7 → 8×8, 4–6 ships, first 4-length and more combos
        case 11: return BattleshipLevelConfig(rows: 6, cols: 6, shipLengths: [2, 2, 3, 3])
        case 12: return BattleshipLevelConfig(rows: 6, cols: 6, shipLengths: [2, 3, 4])
        case 13: return BattleshipLevelConfig(rows: 6, cols: 6, shipLengths: [2, 2, 3, 4])
        case 14: return BattleshipLevelConfig(rows: 7, cols: 7, shipLengths: [2, 2, 3, 3])
        case 15: return BattleshipLevelConfig(rows: 7, cols: 7, shipLengths: [2, 3, 3, 4])
        case 16: return BattleshipLevelConfig(rows: 7, cols: 7, shipLengths: [2, 2, 3, 3, 4])
        case 17: return BattleshipLevelConfig(rows: 7, cols: 7, shipLengths: [2, 2, 3, 4, 4])
        case 18: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 2, 3, 3, 4])
        case 19: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 3, 3, 3, 4])
        case 20: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 2, 3, 3, 4, 4])
        // Expert 21–30: 8×8 dense, 5–7 ships, mixed lengths, “puzzle” feel
        case 21: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 2, 3, 3, 4])
        case 22: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 3, 3, 4, 4])
        case 23: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 2, 3, 3, 4, 4])
        case 24: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 2, 2, 3, 4, 4])
        case 25: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 3, 3, 3, 4, 4])
        case 26: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 2, 3, 3, 3, 4])
        case 27: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 2, 3, 3, 4, 4, 4])
        case 28: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 2, 2, 3, 3, 4, 4])
        case 29: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 2, 3, 3, 3, 4, 4])
        case 30: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 2, 3, 3, 4, 4, 4])
        default: return BattleshipLevelConfig(rows: 8, cols: 8, shipLengths: [2, 3, 3, 4, 4])
        }
    }
}

/// Config for one Minesweeper level: grid size and mine count.
/// 30 levels with clear progression: grid grows, more mines.
struct MinesweeperLevelConfig {
    let rows: Int
    let cols: Int
    let mineCount: Int

    static func config(forLevel levelNumber: Int) -> MinesweeperLevelConfig {
        switch levelNumber {
        case 1: return MinesweeperLevelConfig(rows: 4, cols: 4, mineCount: 2)
        case 2: return MinesweeperLevelConfig(rows: 4, cols: 4, mineCount: 3)
        case 3: return MinesweeperLevelConfig(rows: 5, cols: 5, mineCount: 4)
        case 4: return MinesweeperLevelConfig(rows: 5, cols: 5, mineCount: 5)
        case 5: return MinesweeperLevelConfig(rows: 5, cols: 5, mineCount: 6)
        case 6: return MinesweeperLevelConfig(rows: 6, cols: 6, mineCount: 6)
        case 7: return MinesweeperLevelConfig(rows: 6, cols: 6, mineCount: 8)
        case 8: return MinesweeperLevelConfig(rows: 6, cols: 6, mineCount: 10)
        case 9: return MinesweeperLevelConfig(rows: 6, cols: 6, mineCount: 12)
        case 10: return MinesweeperLevelConfig(rows: 7, cols: 7, mineCount: 10)
        case 11: return MinesweeperLevelConfig(rows: 7, cols: 7, mineCount: 12)
        case 12: return MinesweeperLevelConfig(rows: 7, cols: 7, mineCount: 14)
        case 13: return MinesweeperLevelConfig(rows: 7, cols: 7, mineCount: 16)
        case 14: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 12)
        case 15: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 15)
        case 16: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 18)
        case 17: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 20)
        case 18: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 22)
        case 19: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 24)
        case 20: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 26)
        case 21: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 28)
        case 22: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 30)
        case 23: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 32)
        case 24: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 34)
        case 25: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 36)
        case 26: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 38)
        case 27: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 40)
        case 28: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 42)
        case 29: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 44)
        case 30: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 46)
        default: return MinesweeperLevelConfig(rows: 8, cols: 8, mineCount: 30)
        }
    }
}
