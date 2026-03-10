//
//  AppRouter.swift
//  NLZM2CH
//

import SwiftUI

enum AppRoute: Hashable {
    case hub
    case gameModePicker(hintsEnabled: Bool)
    case levelMap(GameMode)
    case game(GameMode, levelNumber: Int, hintsEnabled: Bool)
    case learn
    case lessonDetail(lessonId: String)
    case progress
}
