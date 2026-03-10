//
//  DiagonalTextureOverlay.swift
//  NLZM2CH
//

import SwiftUI

struct DiagonalTextureOverlay: View {
    var lineSpacing: CGFloat = 24
    var opacity: Double = 0.06

    var body: some View {
        GeometryReader { geo in
            let count = Int(geo.size.width / lineSpacing) + Int(geo.size.height / lineSpacing) + 2
            let h = geo.size.height
            Path { path in
                for i in -count...count {
                    let offset = CGFloat(i) * lineSpacing
                    path.move(to: CGPoint(x: offset, y: -10))
                    path.addLine(to: CGPoint(x: offset + h, y: h + 10))
                }
            }
            .stroke(AppColors.textPrimary, lineWidth: 1)
            .opacity(opacity)
        }
        .allowsHitTesting(false)
    }
}
