//
//  LevelMapView.swift
//  NLZM2CH
//

import SwiftUI

struct LevelMapView: View {
    let gameMode: GameMode
    let hintsEnabled: Bool
    @ObservedObject var persistence: PersistenceManager
    @State private var selectedDifficulty: Difficulty = .beginner

    private var levels: [Level] {
        let all = SeededData.levels(for: gameMode, persistence: persistence)
        return all.filter { selectedDifficulty.levelRange.contains($0.number) }
    }

    private var zoneName: String {
        switch gameMode {
        case .battleship: return "Fleet"
        case .minesweeper: return "Minesweeper"
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionLabel(text: zoneName)
                difficultyPicker
                ForEach(levels) { level in
                    levelCard(level)
                }
            }
            .padding(20)
        }
        .background(AppBackgroundView())
        .navigationBarTitleDisplayMode(.inline)
    }

    private var difficultyPicker: some View {
        HStack(spacing: 6) {
            ForEach(Difficulty.allCases) { d in
                Button {
                    selectedDifficulty = d
                } label: {
                    Text(d.displayName.uppercased())
                        .font(.caption.weight(.bold))
                        .tracking(0.8)
                        .foregroundColor(selectedDifficulty == d ? AppColors.backgroundDeep : AppColors.textSecondary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(selectedDifficulty == d ? AppColors.accentMint : AppColors.cardGreen)
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
    }

    @ViewBuilder
    private func levelCard(_ level: Level) -> some View {
        if level.isUnlocked {
            NavigationLink(destination: gameDestination(levelNumber: level.number)) {
                levelCardContent(level)
            }
            .buttonStyle(ScaleButtonStyle())
        } else {
            levelCardContent(level)
                .opacity(0.65)
        }
    }

    private func levelCardContent(_ level: Level) -> some View {
        HStack(spacing: 14) {
            Text("\(level.number)")
                .font(.headline.weight(.bold))
                .foregroundColor(level.isUnlocked ? AppColors.backgroundDeep : AppColors.textSecondary)
                .frame(width: 40, height: 40)
                .background(level.isUnlocked ? AppColors.accentMint : AppColors.backgroundDeep.opacity(0.6))
            VStack(alignment: .leading, spacing: 4) {
                Text(level.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(AppColors.textPrimary)
                Text(level.objective)
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(2)
                if let best = level.bestScore {
                    Text(level.gameMode == .minesweeper ? "Best: \(max(0, 10000 - best))s" : "Best: \(best)")
                        .font(.caption2)
                        .foregroundColor(AppColors.accentMint)
                }
            }
            Spacer()
            Image(systemName: level.isUnlocked ? "chevron.right" : "lock.fill")
                .font(.caption.weight(.semibold))
                .foregroundColor(level.isUnlocked ? AppColors.accentMint : AppColors.textSecondary)
        }
        .padding(16)
        .background(AppColors.cardGreen)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(level.isUnlocked ? AppColors.accentMint : AppColors.textSecondary.opacity(0.5))
                .frame(width: 3)
                .frame(maxHeight: .infinity)
        }
    }

    @ViewBuilder
    private func gameDestination(levelNumber: Int) -> some View {
        switch gameMode {
        case .battleship:
            BattleshipGameView(levelNumber: levelNumber, hintsEnabled: hintsEnabled, persistence: persistence)
        case .minesweeper:
            MinesweeperGameView(levelNumber: levelNumber, hintsEnabled: hintsEnabled, persistence: persistence)
        }
    }
}
