//
//  AccentBlockStyle.swift
//  NLZM2CH
//

import SwiftUI

/// Section label: uppercase, small, mint. New design system.
struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.caption.weight(.semibold))
            .tracking(1.2)
            .foregroundColor(AppColors.accentMint)
    }
}

/// Block with thick left accent bar. Flat fill, no rounded stroke.
struct AccentBlock<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    var body: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(AppColors.accentMint)
                .frame(width: 4)
            content
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppColors.cardGreen)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Primary button: full width, sharp corners, bold.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.bold))
            .foregroundColor(AppColors.backgroundDeep)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(AppColors.accentMint)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}
