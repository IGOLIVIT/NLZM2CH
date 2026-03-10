//
//  LessonListView.swift
//  NLZM2CH
//

import SwiftUI

struct LessonListView: View {
    @ObservedObject var persistence: PersistenceManager

    private var lessonsByGroup: [(LessonGroup, [Lesson])] {
        let all = SeededData.lessons.map { lesson in
            Lesson(
                id: lesson.id,
                title: lesson.title,
                bodyText: lesson.bodyText,
                group: lesson.group,
                drillType: lesson.drillType,
                isCompleted: persistence.lessonsCompletedIds.contains(lesson.id)
            )
        }
        return Dictionary(grouping: all, by: { $0.group })
            .sorted { g1, g2 in
                let order: [LessonGroup] = [.basics, .timing, .mistakes, .advanced]
                return (order.firstIndex(of: g1.key) ?? 0) < (order.firstIndex(of: g2.key) ?? 0)
            }
            .map { ($0.key, $0.value) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                SectionLabel(text: "Tactics & strategy")
                ForEach(lessonsByGroup, id: \.0) { group, lessons in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(group.rawValue.uppercased())
                            .font(.caption2.weight(.bold))
                            .tracking(1)
                            .foregroundColor(AppColors.textSecondary)
                        ForEach(lessons) { lesson in
                            NavigationLink(destination: LessonDetailView(lessonId: lesson.id, persistence: persistence)) {
                                HStack(spacing: 14) {
                                    Image(systemName: lesson.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .font(.body)
                                        .foregroundColor(lesson.isCompleted ? AppColors.accentMint : AppColors.textSecondary.opacity(0.6))
                                    Text(lesson.title)
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(AppColors.textPrimary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(AppColors.textSecondary)
                                }
                                .padding(14)
                                .background(AppColors.cardGreen)
                                .overlay(alignment: .leading) {
                                    Rectangle()
                                        .fill(lesson.isCompleted ? AppColors.accentMint : AppColors.textSecondary.opacity(0.3))
                                        .frame(width: 3)
                                        .frame(maxHeight: .infinity)
                                }
                            }
                            .buttonStyle(ScaleButtonStyle())
                        }
                    }
                }
            }
            .padding(20)
        }
        .background(AppBackgroundView())
        .navigationBarTitleDisplayMode(.inline)
    }
}
