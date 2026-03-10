//
//  Stats.swift
//  NLZM2CH
//

import Foundation

struct AppStats: Codable, Equatable {
    var sessionsPlayed: Int
    var bestAccuracy: Double
    var longestStreak: Int
    var lessonsCompleted: Int
    var achievementsUnlocked: Int

    static let empty = AppStats(
        sessionsPlayed: 0,
        bestAccuracy: 0,
        longestStreak: 0,
        lessonsCompleted: 0,
        achievementsUnlocked: 0
    )
}
