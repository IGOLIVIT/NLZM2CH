//
//  OnboardingView.swift
//  NLZM2CH
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var persistence: PersistenceManager
    @State private var page: Int = 0

    private let pages: [(title: String, subtitle: String)] = [
        ("Find the ships", "Tap cells to shoot. Sink all ships on the grid."),
        ("Learn tactics", "Short lessons and drills to improve your strategy."),
        ("Track your fleet", "Stats, levels, and achievements."),
    ]

    var body: some View {
        ZStack {
            AppBackgroundView()
            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(0..<3, id: \.self) { index in
                        pageContent(index: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: page)

                barPageIndicator
                continueButton
            }
        }
    }

    private func pageContent(index: Int) -> some View {
        VStack(spacing: 32) {
            Spacer()
            illustration(for: index)
                .frame(height: 140)
            VStack(spacing: 12) {
                Text(pages[index].title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.center)
                Text(pages[index].subtitle)
                    .font(.body)
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            Spacer()
        }
    }

    @ViewBuilder
    private func illustration(for index: Int) -> some View {
        switch index {
        case 0:
            ZStack {
                SeaGridShape(rows: 4, cols: 4)
                    .stroke(AppColors.cardStroke, lineWidth: 2)
                    .frame(width: 100, height: 100)
                BoatShape()
                    .fill(AppColors.accentMint)
                    .frame(width: 36, height: 24)
                    .offset(y: -8)
            }
        case 1:
            HStack(spacing: 20) {
                ForEach(0..<3, id: \.self) { _ in
                    Image(systemName: "water.waves")
                        .font(.system(size: 36))
                        .foregroundColor(AppColors.accentMint)
                }
            }
        case 2:
            WavesChartShape()
                .stroke(AppColors.accentMint, lineWidth: 3)
                .frame(width: 120, height: 56)
        default:
            EmptyView()
        }
    }

    private var barPageIndicator: some View {
        HStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2)
                    .fill(page == i ? AppColors.accentMint : AppColors.textSecondary.opacity(0.4))
                    .frame(width: page == i ? 24 : 8, height: 4)
            }
        }
        .padding(.bottom, 24)
    }

    private var continueButton: some View {
        Button {
            if page < 2 {
                withAnimation(.easeInOut(duration: 0.25)) { page += 1 }
            } else {
                persistence.hasCompletedOnboarding = true
            }
        } label: {
            Text("Set sail")
        }
        .buttonStyle(PrimaryButtonStyle())
        .padding(.horizontal, 24)
        .padding(.bottom, 48)
    }
}

struct SeaGridShape: Shape {
    var rows: Int
    var cols: Int
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width / CGFloat(cols)
        let h = rect.height / CGFloat(rows)
        for r in 0...rows {
            p.move(to: CGPoint(x: 0, y: CGFloat(r) * h))
            p.addLine(to: CGPoint(x: rect.width, y: CGFloat(r) * h))
        }
        for c in 0...cols {
            p.move(to: CGPoint(x: CGFloat(c) * w, y: 0))
            p.addLine(to: CGPoint(x: CGFloat(c) * w, y: rect.height))
        }
        return p
    }
}

struct BoatShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: w * 0.5, y: 0))
        p.addLine(to: CGPoint(x: w, y: h))
        p.addLine(to: CGPoint(x: 0, y: h))
        p.closeSubpath()
        return p
    }
}

struct WavesChartShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: 0, y: h * 0.7))
        p.addCurve(to: CGPoint(x: w * 0.25, y: h * 0.5), control1: CGPoint(x: w * 0.1, y: h), control2: CGPoint(x: w * 0.2, y: h * 0.3))
        p.addCurve(to: CGPoint(x: w * 0.5, y: h * 0.6), control1: CGPoint(x: w * 0.35, y: h * 0.4), control2: CGPoint(x: w * 0.45, y: h * 0.8))
        p.addCurve(to: CGPoint(x: w * 0.75, y: h * 0.35), control1: CGPoint(x: w * 0.6, y: h * 0.5), control2: CGPoint(x: w * 0.7, y: h * 0.2))
        p.addCurve(to: CGPoint(x: w, y: h * 0.5), control1: CGPoint(x: w * 0.85, y: h * 0.25), control2: CGPoint(x: w, y: h * 0.4))
        return p
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

#Preview {
    OnboardingView(persistence: PersistenceManager.shared)
}
