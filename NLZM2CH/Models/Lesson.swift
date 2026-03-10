//
//  Lesson.swift
//  NLZM2CH
//

import Foundation

enum LessonGroup: String, Codable, CaseIterable {
    case basics = "Basics"
    case timing = "Timing"
    case mistakes = "Mistakes"
    case advanced = "Advanced"
}

struct Lesson: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let bodyText: String
    let group: LessonGroup
    let drillType: DrillType
    var isCompleted: Bool

    enum DrillType: String, Codable {
        case pulseRing = "pulse_ring"
        case laneSequence = "lane_sequence"
        case focusWindow = "focus_window"
        case battleshipGrid = "battleship_grid"
    }
}
