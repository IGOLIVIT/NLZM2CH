//
//  SeededData.swift
//  NLZM2CH
//

import Foundation

enum SeededData {

    static let tips: [String] = [
        "Use row and column hints to narrow down ship positions.",
        "Start from the corners; ships often touch the edges.",
        "After a hit, try adjacent cells to find the rest of the ship.",
        "Short sessions keep your focus sharp.",
        "Track which rows and columns are fully cleared.",
        "One ship at a time: sink it completely before spreading out.",
        "Pause between battles to plan your next strategy.",
        "Warm up with small grids before tackling the open sea.",
        "If you feel stuck, use the hint numbers to eliminate zones.",
        "Fewer shots mean a better score; aim carefully.",
        "Diagonal patterns can help cover the grid efficiently.",
        "Larger ships are easier to find but need more hits.",
        "A calm captain sees patterns clearly.",
        "One clean fleet run is worth many rushed attempts.",
        "Try different search patterns each battle.",
        "Check the ship's log — lessons teach better tactics.",
        "With hints on, use the totals to plan your next salvo.",
        "Steady aim beats random fire.",
        "After a miss, the ship is elsewhere in that row or column.",
        "Your accuracy improves with calm focus.",
        "Mark mental zones: which waters are still possible.",
        "Avoid shooting the same cell twice.",
        "Small grids teach precision before the big fleet.",
        "Review your fleet stats to see what to improve.",
        "Every admiral started with small grids.",
        "Ships never overlap; use that to eliminate cells.",
        "The fleet unlocks step by step.",
        "Today's mission: one strategy at a time.",
        "Rest when shots feel random; return to the fleet later.",
        "Row and column sums add up to total ship cells.",
        "Minesweeper: tap to reveal, long-press to flag a mine.",
        "Numbers show how many mines are in the 8 surrounding cells.",
        "Start from corners or edges — fewer neighbors to consider.",
        "Flag cells you're sure are mines to avoid tapping them.",
        "Clear open areas first; numbers appear at the borders.",
    ]

    static var achievements: [Achievement] {
        [
            Achievement(id: "first_hit", title: "First Hit", description: "Complete your first Sea Battle level", iconName: "water.waves", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "efficient_hunter", title: "Efficient Hunter", description: "Sink all ships with few wasted shots", iconName: "star.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "no_miss_run", title: "No Miss", description: "Complete a level with no missed shots", iconName: "checkmark.circle.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "calm_hands", title: "Calm Commander", description: "Complete 10 levels", iconName: "hand.raised.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "rhythm_keeper", title: "Ship Sinker", description: "Sink a 4-cell ship", iconName: "rectangle.split.5x1", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "window_master", title: "Grid Master", description: "Complete an 8×8 level", iconName: "square.grid.3x3", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "streak_10", title: "Ten Levels", description: "Complete 10 levels in total", iconName: "flame.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "lesson_5", title: "Five Lessons", description: "Complete 5 lessons", iconName: "book.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "all_beginner", title: "Beginner Clear", description: "Complete all Beginner levels", iconName: "leaf.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "skilled_timing", title: "Skilled Navigator", description: "Complete a Skilled level", iconName: "clock.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "expert_ready", title: "Expert Ready", description: "Unlock Expert difficulty", iconName: "crown.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "full_course", title: "Full Course", description: "Complete all lessons", iconName: "graduationcap.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "fleet_master", title: "Fleet Master", description: "Complete level 30", iconName: "star.circle.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "minesweeper_first", title: "First Clear", description: "Complete your first Minesweeper level", iconName: "circle.grid.3x3.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "minesweeper_10", title: "Sweeper Pro", description: "Complete 10 Minesweeper levels", iconName: "flame.fill", isUnlocked: false, unlockedAt: nil),
            Achievement(id: "minesweeper_master", title: "Minesweeper Master", description: "Complete Minesweeper level 30", iconName: "star.circle.fill", isUnlocked: false, unlockedAt: nil),
        ]
    }

    static func levels(for gameMode: GameMode, persistence: PersistenceManager) -> [Level] {
        let titles: [String]
        let objectives: [String]
        let badges: [String]
        switch gameMode {
        case .battleship:
            titles = battleshipLevelTitles
            objectives = battleshipLevelObjectives
            badges = battleshipLevelBadges
        case .minesweeper:
            titles = minesweeperLevelTitles
            objectives = minesweeperLevelObjectives
            badges = minesweeperLevelBadges
        }
        return (1...30).map { num in
            let key = persistence.levelKey(gameMode: gameMode, levelNumber: num)
            return Level(
                id: key,
                gameMode: gameMode,
                number: num,
                title: titles[num - 1],
                objective: objectives[num - 1],
                badgeIcon: badges[num - 1],
                bestScore: persistence.getBestScore(gameMode: gameMode, levelNumber: num),
                isUnlocked: persistence.isLevelUnlocked(gameMode: gameMode, levelNumber: num)
            )
        }
    }

    private static let battleshipLevelTitles: [String] = (1...30).map { "Level \($0)" }

    private static let battleshipLevelObjectives: [String] = [
        "1 ship (2) on 4×4 — first shot",
        "2 small ships on 4×4",
        "1 ship (3) on 4×4 — find the line",
        "2 ships (2 and 3) on 4×4",
        "2 ships on 5×5",
        "2 ships (2 and 3) on 5×5",
        "2 ships (3 each) on 5×5",
        "3 ships on 5×5",
        "3 ships on 6×6 — mixed lengths",
        "4 ships on 6×6 — first four",
        "4 ships on 6×6 — same combo",
        "3 ships including a 4 on 6×6",
        "4 ships including a 4 on 6×6",
        "4 ships on 7×7",
        "4 ships (one length 4) on 7×7",
        "5 ships on 7×7",
        "5 ships, two 4s on 7×7",
        "5 ships on 8×8 — open sea",
        "5 ships (three 3s) on 8×8",
        "6 ships on 8×8",
        "5 ships on 8×8 — dense",
        "5 ships, two 4s on 8×8",
        "6 ships on 8×8 — logic",
        "6 ships, three 2s on 8×8",
        "6 ships, three 3s on 8×8",
        "6 ships, mixed on 8×8",
        "7 ships on 8×8",
        "7 ships, many 2s on 8×8",
        "7 ships on 8×8 — expert",
        "7 ships on 8×8 — fleet master",
    ]

    private static let battleshipLevelBadges: [String] = [
        "water.waves", "water.waves", "drop.triangle.fill", "drop.triangle.fill", "drop.triangle.fill",
        "flag.fill", "flag.fill", "flag.fill", "flag.fill", "flag.fill",
        "flag.fill", "flag.fill", "flag.fill", "flag.fill", "flag.fill",
        "crown.fill", "crown.fill", "crown.fill", "crown.fill", "crown.fill",
        "crown.fill", "crown.fill", "crown.fill", "crown.fill", "crown.fill",
        "star.fill", "star.fill", "star.fill", "star.fill", "star.fill",
    ]

    private static let minesweeperLevelTitles: [String] = (1...30).map { "Level \($0)" }

    private static let minesweeperLevelObjectives: [String] = [
        "4×4, 2 mines — first step",
        "4×4, 3 mines",
        "5×5, 4 mines",
        "5×5, 5 mines",
        "5×5, 6 mines",
        "6×6, 6 mines",
        "6×6, 8 mines",
        "6×6, 10 mines",
        "6×6, 12 mines",
        "7×7, 10 mines",
        "7×7, 12 mines",
        "7×7, 14 mines",
        "7×7, 16 mines",
        "8×8, 12 mines",
        "8×8, 15 mines",
        "8×8, 18 mines",
        "8×8, 20 mines",
        "8×8, 22 mines",
        "8×8, 24 mines",
        "8×8, 26 mines",
        "8×8, 28 mines",
        "8×8, 30 mines",
        "8×8, 32 mines",
        "8×8, 34 mines",
        "8×8, 36 mines",
        "8×8, 38 mines",
        "8×8, 40 mines",
        "8×8, 42 mines",
        "8×8, 44 mines",
        "8×8, 46 mines — master",
    ]

    private static let minesweeperLevelBadges: [String] = [
        "circle.grid.3x3", "circle.grid.3x3", "flame", "flame", "flame",
        "flag.fill", "flag.fill", "flag.fill", "flag.fill", "flag.fill",
        "flag.fill", "flag.fill", "flag.fill", "flag.fill", "flag.fill",
        "crown.fill", "crown.fill", "crown.fill", "crown.fill", "crown.fill",
        "crown.fill", "crown.fill", "crown.fill", "crown.fill", "crown.fill",
        "star.fill", "star.fill", "star.fill", "star.fill", "star.fill",
    ]

    static let lessons: [Lesson] = {
        let groups: [(LessonGroup, [(String, String, Lesson.DrillType)])] = [
            (.basics, [
                ("What is Sea Battle?", "You have a grid and hidden ships. Tap cells to shoot. Hit all ship cells to sink a ship. Sink every ship to win.", .battleshipGrid),
                ("Row and column hints", "With hints on, numbers show how many ship cells are in each row and column. Use them to plan.", .battleshipGrid),
                ("Hit and miss", "A hit turns the cell green. A miss turns it gray. Ships are horizontal or vertical, never diagonal.", .battleshipGrid),
                ("One ship at a time", "After a hit, tap adjacent cells (up, down, left, right) to find the rest of that ship.", .battleshipGrid),
                ("Grid size", "Larger grids have more cells and more ships. Start with small grids to learn.", .battleshipGrid),
            ]),
            (.timing, [
                ("Search patterns", "Try a checkerboard or row-by-row pattern to cover the grid without wasting shots.", .battleshipGrid),
                ("Use the totals", "Row and column totals must match the number of ship cells. If a row has 0, skip it.", .battleshipGrid),
                ("Corners and edges", "Ships can sit along edges. Don’t ignore the sides of the grid.", .battleshipGrid),
                ("Elimination", "After a miss, you know that cell is water. Use that to narrow possibilities.", .battleshipGrid),
                ("Sink before spreading", "Finish sinking one ship before hunting for the next. Fewer wasted shots.", .battleshipGrid),
            ]),
            (.mistakes, [
                ("Why we guess wrong", "Random tapping wastes shots. Use hints and logic to aim.", .battleshipGrid),
                ("Double taps", "Never tap the same cell twice. Track where you’ve already shot.", .battleshipGrid),
                ("Rushing", "Take a moment to look at the row and column numbers before each shot.", .battleshipGrid),
                ("Ignoring hints", "The totals are there to help. A row with total 0 has no ship.", .battleshipGrid),
                ("Giving up too soon", "Even hard levels have a solution. Eliminate step by step.", .battleshipGrid),
            ]),
            (.advanced, [
                ("Score", "Fewer shots mean a better score. Plan each shot.", .battleshipGrid),
                ("Large grids", "On 8×8, use the hints to focus on promising rows and columns first.", .battleshipGrid),
                ("Multiple ships", "When several ships remain, target areas where the totals are high.", .battleshipGrid),
                ("No-hint mode", "Turn hints off to test your logic. Start with small grids.", .battleshipGrid),
                ("Putting it together", "Combine patterns, hints, and elimination. Practice regularly.", .battleshipGrid),
            ]),
        ]
        var list: [Lesson] = []
        var id = 0
        for (group, items) in groups {
            for (title, body, drill) in items {
                id += 1
                list.append(Lesson(
                    id: "lesson_\(id)",
                    title: title,
                    bodyText: body,
                    group: group,
                    drillType: drill,
                    isCompleted: false
                ))
            }
        }
        return list
    }()
}
