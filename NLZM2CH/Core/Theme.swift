//
//  Theme.swift
//  NLZM2CH
//

import SwiftUI

/// App color tokens. Use Asset catalog names; fallbacks for safety.
enum AppColors {
    static var backgroundDeep: Color {
        Color("BackgroundDeep", bundle: .main)
    }
    static var accentMint: Color {
        Color("AccentMint", bundle: .main)
    }
    static var accentGold: Color {
        Color("AccentGold", bundle: .main)
    }
    static var cardGreen: Color {
        Color("CardGreen", bundle: .main)
    }
    static var cardStroke: Color {
        Color("CardStroke", bundle: .main)
    }
    static var textPrimary: Color {
        Color("TextPrimary", bundle: .main)
    }
    static var textSecondary: Color {
        Color("TextSecondary", bundle: .main)
    }
    static var danger: Color {
        Color("Danger", bundle: .main)
    }

    // Fallbacks if assets missing
    private static let fallbackBackground = Color(red: 7/255, green: 27/255, blue: 22/255)
    private static let fallbackMint = Color(red: 35/255, green: 216/255, blue: 165/255)
    private static let fallbackGold = Color(red: 244/255, green: 196/255, blue: 78/255)
    private static let fallbackCard = Color(red: 14/255, green: 42/255, blue: 34/255)
    private static let fallbackStroke = Color(red: 42/255, green: 142/255, blue: 115/255)
    private static let fallbackText = Color(red: 234/255, green: 246/255, blue: 241/255)
    private static let fallbackTextSec = Color(red: 169/255, green: 200/255, blue: 188/255)
    private static let fallbackDanger = Color(red: 1, green: 77/255, blue: 77/255)
}
