//
//  AppBackgroundView.swift
//  NLZM2CH
//

import SwiftUI

/// Full-screen background: solid dark + subtle grid. Same colors, new look.
struct AppBackgroundView: View {
    var body: some View {
        ZStack {
            AppColors.backgroundDeep
                .ignoresSafeArea()
            GridPatternOverlay()
                .ignoresSafeArea()
        }
    }
}

/// Coarse grid (graph-paper style). Same palette.
struct GridPatternOverlay: View {
    var spacing: CGFloat = 32
    var opacity: Double = 0.08

    var body: some View {
        GeometryReader { geo in
            let cols = Int(geo.size.width / spacing) + 2
            let rows = Int(geo.size.height / spacing) + 2
            Path { path in
                for i in 0..<cols {
                    let x = CGFloat(i) * spacing
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: geo.size.height))
                }
                for i in 0..<rows {
                    let y = CGFloat(i) * spacing
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: geo.size.width, y: y))
                }
            }
            .stroke(AppColors.textPrimary, lineWidth: 1)
            .opacity(opacity)
        }
        .allowsHitTesting(false)
    }
}
