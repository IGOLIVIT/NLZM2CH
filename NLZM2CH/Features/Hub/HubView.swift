//
//  HubView.swift
//  NLZM2CH
//

import SwiftUI

struct HubView: View {
    @ObservedObject var persistence: PersistenceManager

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                todaysFocusBlock
                playSection
                learnBlock
                progressBlock
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppBackgroundView())
        .navigationBarTitleDisplayMode(.inline)
    }

    private var todaysFocusBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Captain's note")
            Text(persistence.todayTip())
                .font(.body)
                .foregroundColor(AppColors.textPrimary)
                .lineLimit(3)
                .minimumScaleFactor(0.9)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(AppColors.cardGreen)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(AppColors.accentMint)
                .frame(width: 4)
                .frame(maxHeight: .infinity)
        }
        .onTapGesture { persistence.advanceDailyTip() }
    }

    private var playSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Fleet")
            HStack(spacing: 12) {
                NavigationLink(destination: ModePickerView(hintsEnabled: true)) {
                    playTile(title: "With hints", subtitle: "Row & column totals", icon: "list.number")
                }
                .buttonStyle(ScaleButtonStyle())
                NavigationLink(destination: ModePickerView(hintsEnabled: false)) {
                    playTile(title: "No hints", subtitle: "Logic only", icon: "scope")
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
    }

    private func playTile(title: String, subtitle: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(AppColors.accentMint)
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundColor(AppColors.textPrimary)
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 100)
        .padding(14)
        .background(AppColors.cardGreen)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(AppColors.accentMint)
                .frame(width: 3)
                .frame(maxHeight: .infinity)
        }
    }

    private var learnBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Ship's log")
            NavigationLink(destination: LessonListView(persistence: persistence)) {
                HStack(spacing: 14) {
                    Image(systemName: "book.closed.fill")
                        .font(.title2)
                        .foregroundColor(AppColors.accentGold)
                        .frame(width: 44, height: 44)
                        .background(AppColors.backgroundDeep.opacity(0.6))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Tactics & strategy")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AppColors.textPrimary)
                        Text("Hints, patterns, sinking ships")
                            .font(.caption)
                            .foregroundColor(AppColors.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppColors.textSecondary)
                }
                .padding(16)
                .background(AppColors.cardGreen)
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(AppColors.accentGold.opacity(0.8))
                        .frame(width: 4)
                        .frame(maxHeight: .infinity)
                }
            }
            .buttonStyle(ScaleButtonStyle())
        }
    }

    private var progressBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(text: "Fleet stats")
            NavigationLink(destination: ProgressScreenView(persistence: persistence)) {
                HStack(spacing: 14) {
                    Image(systemName: "flag.fill")
                        .font(.title2)
                        .foregroundColor(AppColors.accentMint)
                        .frame(width: 44, height: 44)
                        .background(AppColors.backgroundDeep.opacity(0.6))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Battles & achievements")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AppColors.textPrimary)
                        Text("Sessions, levels, badges")
                            .font(.caption)
                            .foregroundColor(AppColors.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppColors.textSecondary)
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
            .buttonStyle(ScaleButtonStyle())
        }
    }
}
