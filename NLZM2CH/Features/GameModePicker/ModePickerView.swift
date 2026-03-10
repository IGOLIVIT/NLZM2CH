//
//  ModePickerView.swift
//  NLZM2CH
//

import SwiftUI

struct ModePickerView: View {
    let hintsEnabled: Bool
    @EnvironmentObject var persistence: PersistenceManager

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 6) {
                    SectionLabel(text: "Set sail")
                    Text(hintsEnabled ? "Row and column totals will show on the grid." : "No totals — find every ship by logic and elimination.")
                        .font(.subheadline)
                        .foregroundColor(AppColors.textSecondary)
                }

                ForEach(GameMode.allCases) { mode in
                    NavigationLink(destination: LevelMapView(gameMode: mode, hintsEnabled: hintsEnabled, persistence: persistence)) {
                        HStack(spacing: 16) {
                            Image(systemName: mode.iconName)
                                .font(.title2)
                                .foregroundColor(AppColors.accentMint)
                                .frame(width: 48, height: 48)
                                .background(AppColors.backgroundDeep.opacity(0.6))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(mode.displayName)
                                    .font(.headline.weight(.bold))
                                    .foregroundColor(AppColors.textPrimary)
                                Text(mode.shortDescription)
                                    .font(.caption)
                                    .foregroundColor(AppColors.textSecondary)
                                    .lineLimit(2)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(AppColors.textSecondary)
                        }
                        .padding(18)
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
            .padding(20)
        }
        .background(AppBackgroundView())
        .navigationBarTitleDisplayMode(.inline)
    }
}
