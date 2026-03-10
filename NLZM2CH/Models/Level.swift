//
//  Level.swift
//  NLZM2CH
//

import Foundation

struct Level: Identifiable, Codable, Equatable {
    let id: String
    let gameMode: GameMode
    let number: Int
    let title: String
    let objective: String
    let badgeIcon: String // SF Symbol or "leaf", "crown", "spark"
    var bestScore: Int?
    var isUnlocked: Bool

    var difficulty: Difficulty {
        if (1...10).contains(number) { return .beginner }
        if (11...20).contains(number) { return .skilled }
        return .expert
    }
}

struct LevelZone: Identifiable {
    let id: String
    let name: String
    let levels: [Level]
}
