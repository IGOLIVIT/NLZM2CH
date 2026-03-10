//
//  ProgressView.swift
//  NLZM2CH
//

import SwiftUI

struct ProgressScreenView: View {
    @ObservedObject var persistence: PersistenceManager
    @State private var showResetAlert: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                statsBlock
                achievementsBlock
                resetButton
            }
            .padding(20)
        }
        .background(AppBackgroundView())
        .navigationBarTitleDisplayMode(.inline)
        .alert("Reset fleet progress?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                persistence.resetProgress()
            }
        } message: {
            Text("All battles, levels, and badges will be cleared. You will see the intro again.")
        }
    }

    private var statsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Fleet stats")
            let s = persistence.stats
            VStack(spacing: 0) {
                statRow("Battles fought", value: "\(s.sessionsPlayed)")
                Divider().background(AppColors.cardStroke.opacity(0.5)).padding(.leading, 16)
                statRow("Best accuracy", value: String(format: "%.0f%%", s.bestAccuracy))
                Divider().background(AppColors.cardStroke.opacity(0.5)).padding(.leading, 16)
                statRow("Longest streak", value: "\(s.longestStreak)")
                Divider().background(AppColors.cardStroke.opacity(0.5)).padding(.leading, 16)
                statRow("Lessons completed", value: "\(s.lessonsCompleted)")
                Divider().background(AppColors.cardStroke.opacity(0.5)).padding(.leading, 16)
                statRow("Badges unlocked", value: "\(s.achievementsUnlocked)")
            }
            .padding(16)
            .background(AppColors.cardGreen)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(AppColors.accentMint)
                    .frame(width: 4)
                    .frame(maxHeight: .infinity)
            }
        }
    }

    private func statRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(AppColors.textSecondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundColor(AppColors.textPrimary)
        }
        .padding(.vertical, 10)
    }

    private var achievementsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Badges")
            ForEach(persistence.achievements) { a in
                HStack(spacing: 14) {
                    Image(systemName: a.iconName)
                        .font(.title3)
                        .foregroundColor(a.isUnlocked ? AppColors.accentGold : AppColors.textSecondary.opacity(0.7))
                        .frame(width: 40, height: 40)
                        .background(AppColors.backgroundDeep.opacity(0.5))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(a.title)
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AppColors.textPrimary)
                        Text(a.description)
                            .font(.caption)
                            .foregroundColor(AppColors.textSecondary)
                            .lineLimit(2)
                    }
                    Spacer()
                    if a.isUnlocked {
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundColor(AppColors.accentMint)
                    }
                }
                .padding(14)
                .background(AppColors.cardGreen)
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(a.isUnlocked ? AppColors.accentGold.opacity(0.8) : AppColors.textSecondary.opacity(0.3))
                        .frame(width: 3)
                        .frame(maxHeight: .infinity)
                }
            }
        }
    }

    private var resetButton: some View {
        Button {
            showResetAlert = true
        } label: {
            HStack {
                Image(systemName: "arrow.counterclockwise")
                    .font(.subheadline.weight(.semibold))
                Text("Reset fleet progress")
                    .font(.headline.weight(.bold))
            }
            .foregroundColor(AppColors.danger)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(AppColors.cardGreen)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(AppColors.danger)
                    .frame(width: 4)
                    .frame(maxHeight: .infinity)
            }
        }
        .buttonStyle(ScaleButtonStyle())
    }
}
