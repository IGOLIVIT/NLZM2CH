//
//  LessonDetailView.swift
//  NLZM2CH
//

import SwiftUI

struct LessonDetailView: View {
    let lessonId: String
    @ObservedObject var persistence: PersistenceManager
    @State private var drillComplete: Bool = false
    @State private var markedComplete: Bool = false

    private var lesson: Lesson? {
        SeededData.lessons.first { $0.id == lessonId }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let lesson = lesson {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(lesson.title)
                            .font(.title2.weight(.bold))
                            .foregroundColor(AppColors.textPrimary)
                        Text(lesson.bodyText)
                            .font(.body)
                            .foregroundColor(AppColors.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppColors.cardGreen)
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(AppColors.accentGold.opacity(0.8))
                            .frame(width: 4)
                            .frame(maxHeight: .infinity)
                    }

                    SectionLabel(text: "Practice")
                    drillView(for: lesson)
                        .padding(16)
                        .background(AppColors.cardGreen)
                        .overlay(alignment: .leading) {
                            Rectangle()
                                .fill(AppColors.accentMint.opacity(0.8))
                                .frame(width: 4)
                                .frame(maxHeight: .infinity)
                        }

                    if drillComplete && !persistence.lessonsCompletedIds.contains(lessonId) {
                        Button {
                            persistence.completeLesson(id: lessonId)
                            if persistence.lessonsCompletedIds.count >= 5 {
                                persistence.unlockAchievement(id: "lesson_5")
                            }
                            if persistence.lessonsCompletedIds.count >= SeededData.lessons.count {
                                persistence.unlockAchievement(id: "full_course")
                            }
                            markedComplete = true
                        } label: {
                            Text("Mark complete")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                    if persistence.lessonsCompletedIds.contains(lessonId) || markedComplete {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.subheadline)
                            Text("Completed")
                                .font(.subheadline.weight(.semibold))
                        }
                        .foregroundColor(AppColors.accentMint)
                    }
                }
            }
            .padding(20)
        }
        .background(AppBackgroundView())
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func drillView(for lesson: Lesson) -> some View {
        switch lesson.drillType {
        case .pulseRing, .laneSequence, .focusWindow:
            BattleshipDrillView(onComplete: { drillComplete = true })
        case .battleshipGrid:
            BattleshipDrillView(onComplete: { drillComplete = true })
        }
    }
}

// MARK: - Micro-drill: mini Sea Battle grid

struct BattleshipDrillView: View {
    let onComplete: () -> Void
    @State private var grid: [[BattleshipCellState]] = Array(repeating: Array(repeating: .unknown, count: 3), count: 3)
    @State private var shipCells: [(Int, Int)] = []
    @State private var done = false

    private let rows = 3
    private let cols = 3
    private let cellSize: CGFloat = 56

    var body: some View {
        VStack(spacing: 12) {
            Text("Find the 2-cell ship")
                .font(.caption)
                .foregroundColor(AppColors.textSecondary)
            drillGrid
        }
        .onAppear { placeShip() }
    }

    private var drillGrid: some View {
        VStack(spacing: 2) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<cols, id: \.self) { col in
                        drillCell(row: row, col: col)
                    }
                }
            }
        }
    }

    private func drillCell(row: Int, col: Int) -> some View {
        let state = grid[row][col]
        return Button {
            tap(row: row, col: col)
        } label: {
            Rectangle()
                .fill(drillCellColor(state))
                .overlay(Rectangle().stroke(AppColors.cardStroke.opacity(0.5), lineWidth: 1))
                .frame(width: cellSize, height: cellSize)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(state != .unknown || done)
    }

    private func drillCellColor(_ state: BattleshipCellState) -> Color {
        switch state {
        case .unknown: return AppColors.cardGreen
        case .miss: return AppColors.textSecondary.opacity(0.4)
        case .hit, .sunk: return AppColors.accentMint.opacity(0.8)
        }
    }

    private func placeShip() {
        let horizontal = Bool.random()
        let r = Int.random(in: 0..<rows)
        let c = Int.random(in: 0..<cols)
        if horizontal && c + 1 < cols {
            shipCells = [(r, c), (r, c + 1)]
        } else if !horizontal && r + 1 < rows {
            shipCells = [(r, c), (r + 1, c)]
        } else if horizontal {
            shipCells = [(r, 0), (r, 1)]
        } else {
            shipCells = [(0, c), (1, c)]
        }
    }

    private func tap(row: Int, col: Int) {
        guard grid[row][col] == .unknown else { return }
        if shipCells.contains(where: { $0.0 == row && $0.1 == col }) {
            grid[row][col] = .hit
            var hitCount = 0
            for r in 0..<rows {
                for c in 0..<cols {
                    if grid[r][c] == .hit || grid[r][c] == .sunk { hitCount += 1 }
                }
            }
            if hitCount == 2 {
                for (r, c) in shipCells { grid[r][c] = .sunk }
                done = true
                onComplete()
            }
        } else {
            grid[row][col] = .miss
        }
    }
}
