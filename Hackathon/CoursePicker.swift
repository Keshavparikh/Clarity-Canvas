//
//  CoursePicker.swift
//  Syllabus Survivor
//

import SwiftUI

struct CoursePicker: View {
    @ObservedObject var vm: SyllabusViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionLabel(text: "Classes")
                .padding(.horizontal, Spacing.containerPadding)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.xs) {
                    ForEach(vm.courses) { course in
                        CourseChip(
                            course: course,
                            isSelected: vm.selectedCourse?.id == course.id
                        ) {
                            Task { await vm.select(course: course) }
                        }
                    }
                }
                .padding(.horizontal, Spacing.containerPadding)
                .padding(.vertical, Spacing.base)
            }
        }
    }
}

private struct CourseChip: View {
    let course: Course
    let isSelected: Bool
    let action: () -> Void

    private var displayName: String {
        let name = course.name ?? "Course"
        if name.count > 24 { return String(name.prefix(22)) + "…" }
        return name
    }

    var body: some View {
        Button(action: action) {
            Text(displayName)
                .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? .white : .onSurface)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.focusBlue : Color.surfaceLowest)
                )
                .overlay(
                    Capsule()
                        .strokeBorder(
                            isSelected ? Color.clear : Color.outlineVariant.opacity(0.6),
                            lineWidth: 0.5
                        )
                )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isSelected)
    }
}
