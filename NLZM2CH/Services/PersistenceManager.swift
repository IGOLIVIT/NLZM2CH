//
//  PersistenceManager.swift
//  NLZM2CH
//

import Foundation
import Combine

final class PersistenceManager: ObservableObject {
    static let shared = PersistenceManager()

    private let defaults = UserDefaults.standard
    private enum Keys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let unlockedLevels = "unlockedLevels"
        static let bestScores = "bestScores"
        static let achievements = "achievements"
        static let lessonsCompleted = "lessonsCompleted"
        static let stats = "stats"
        static let dailyTipsIndex = "dailyTipsIndex"
    }

    @Published var hasCompletedOnboarding: Bool {
        didSet { defaults.set(hasCompletedOnboarding, forKey: Keys.hasCompletedOnboarding) }
    }

    @Published var unlockedLevels: Set<String> {
        didSet { saveUnlockedLevels() }
    }

    @Published var bestScores: [String: Int] {
        didSet { saveBestScores() }
    }

    @Published var achievements: [Achievement] {
        didSet { saveAchievements() }
    }

    @Published var lessonsCompletedIds: Set<String> {
        didSet { saveLessonsCompleted() }
    }

    @Published var stats: AppStats {
        didSet { saveStats() }
    }

    var dailyTipsIndex: Int {
        get { defaults.integer(forKey: Keys.dailyTipsIndex) }
        set { defaults.set(newValue, forKey: Keys.dailyTipsIndex) }
    }

    private init() {
        self.hasCompletedOnboarding = defaults.bool(forKey: Keys.hasCompletedOnboarding)
        self.unlockedLevels = Self.loadUnlockedLevels(defaults)
        self.bestScores = Self.loadBestScores(defaults)
        self.achievements = Self.loadAchievements(defaults)
        self.lessonsCompletedIds = Self.loadLessonsCompleted(defaults)
        self.stats = Self.loadStats(defaults)
    }

    private static let defaultUnlockedLevels: Set<String> = ["battleship_1", "minesweeper_1"]

    private static func loadUnlockedLevels(_ d: UserDefaults) -> Set<String> {
        var loaded: Set<String> = []
        if let data = d.data(forKey: Keys.unlockedLevels),
           let decoded = try? JSONDecoder().decode(Set<String>.self, from: data) {
            loaded = decoded
        }
        return loaded.union(defaultUnlockedLevels)
    }

    private func saveUnlockedLevels() {
        if let data = try? JSONEncoder().encode(unlockedLevels) {
            defaults.set(data, forKey: Keys.unlockedLevels)
        }
    }

    private static func loadBestScores(_ d: UserDefaults) -> [String: Int] {
        guard let data = d.data(forKey: Keys.bestScores),
              let decoded = try? JSONDecoder().decode([String: Int].self, from: data) else {
            return [:]
        }
        return decoded
    }

    private func saveBestScores() {
        if let data = try? JSONEncoder().encode(bestScores) {
            defaults.set(data, forKey: Keys.bestScores)
        }
    }

    private static func loadAchievements(_ d: UserDefaults) -> [Achievement] {
        guard let data = d.data(forKey: Keys.achievements),
              let decoded = try? JSONDecoder().decode([Achievement].self, from: data) else {
            return SeededData.achievements
        }
        return decoded
    }

    private func saveAchievements() {
        if let data = try? JSONEncoder().encode(achievements) {
            defaults.set(data, forKey: Keys.achievements)
        }
    }

    private static func loadLessonsCompleted(_ d: UserDefaults) -> Set<String> {
        guard let data = d.data(forKey: Keys.lessonsCompleted),
              let decoded = try? JSONDecoder().decode(Set<String>.self, from: data) else {
            return []
        }
        return decoded
    }

    private func saveLessonsCompleted() {
        if let data = try? JSONEncoder().encode(lessonsCompletedIds) {
            defaults.set(data, forKey: Keys.lessonsCompleted)
        }
    }

    private static func loadStats(_ d: UserDefaults) -> AppStats {
        guard let data = d.data(forKey: Keys.stats),
              let decoded = try? JSONDecoder().decode(AppStats.self, from: data) else {
            return .empty
        }
        return decoded
    }

    private func saveStats() {
        if let data = try? JSONEncoder().encode(stats) {
            defaults.set(data, forKey: Keys.stats)
        }
    }

    func levelKey(gameMode: GameMode, levelNumber: Int) -> String {
        "\(gameMode.rawValue)_\(levelNumber)"
    }

    func isLevelUnlocked(gameMode: GameMode, levelNumber: Int) -> Bool {
        unlockedLevels.contains(levelKey(gameMode: gameMode, levelNumber: levelNumber))
    }

    func unlockLevel(gameMode: GameMode, levelNumber: Int) {
        unlockedLevels.insert(levelKey(gameMode: gameMode, levelNumber: levelNumber))
        if levelNumber < 30 {
            unlockedLevels.insert(levelKey(gameMode: gameMode, levelNumber: levelNumber + 1))
        }
    }

    func setBestScore(gameMode: GameMode, levelNumber: Int, score: Int) {
        let key = levelKey(gameMode: gameMode, levelNumber: levelNumber)
        if bestScores[key] == nil || bestScores[key]! < score {
            bestScores[key] = score
        }
    }

    func getBestScore(gameMode: GameMode, levelNumber: Int) -> Int? {
        bestScores[levelKey(gameMode: gameMode, levelNumber: levelNumber)]
    }

    func recordSession(accuracy: Double, streak: Int) {
        var s = stats
        s.sessionsPlayed += 1
        if accuracy > s.bestAccuracy { s.bestAccuracy = accuracy }
        if streak > s.longestStreak { s.longestStreak = streak }
        s.achievementsUnlocked = achievements.filter(\.isUnlocked).count
        stats = s
    }

    func completeLesson(id: String) {
        lessonsCompletedIds.insert(id)
        var s = stats
        s.lessonsCompleted = lessonsCompletedIds.count
        s.achievementsUnlocked = achievements.filter(\.isUnlocked).count
        stats = s
    }

    func unlockAchievement(id: String) {
        guard let idx = achievements.firstIndex(where: { $0.id == id }), !achievements[idx].isUnlocked else { return }
        achievements[idx].isUnlocked = true
        achievements[idx].unlockedAt = Date()
        var s = stats
        s.achievementsUnlocked = achievements.filter(\.isUnlocked).count
        stats = s
    }

    func todayTip() -> String {
        let index = dailyTipsIndex % SeededData.tips.count
        return SeededData.tips[index]
    }

    func advanceDailyTip() {
        dailyTipsIndex = (dailyTipsIndex + 1) % SeededData.tips.count
    }

    func resetProgress() {
        hasCompletedOnboarding = false
        unlockedLevels = ["battleship_1", "minesweeper_1"]
        bestScores = [:]
        achievements = SeededData.achievements
        lessonsCompletedIds = []
        stats = .empty
        dailyTipsIndex = 0
    }
}
