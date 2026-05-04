//
//  AssignmentRow.swift
//  Syllabus Survivor
//
//  Card-based row with vertical priority bar on the left, per design spec.
//

import SwiftUI

struct AssignmentRow: View {
    let assignment: Assignment
    @State private var expanded = false

    var body: some View {
        HStack(alignment: .top, spacing: 0) {

            // Vertical priority bar
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(assignment.urgency.color)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 0) {

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        expanded.toggle()
                    }
                } label: {
                    HStack(alignment: .top, spacing: Spacing.sm) {

                        VStack(alignment: .leading, spacing: 6) {
                            Text(assignment.displayName)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Color.onSurface)
                                .multilineTextAlignment(.leading)
                                .lineLimit(2)

                            HStack(spacing: 6) {
                                Image(systemName: assignment.urgency.systemImage)
                                    .font(.system(size: 11))
                                    .foregroundStyle(assignment.urgency.color)

                                Text(DateHelpers.formatDueDate(assignment.dueAt))
                                    .font(.system(size: 13))
                                    .foregroundStyle(Color.onSurfaceVariant)
                            }
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 6) {
                            Text(DateHelpers.daysUntil(assignment.dueAt))
                                .font(.system(size: 11, weight: .semibold))
                                .tracking(0.3)
                                .foregroundStyle(assignment.urgency.color)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule().fill(assignment.urgency.softBackground)
                                )

                            Image(systemName: expanded ? "chevron.up" : "chevron.down")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Color.outline)
                        }
                    }
                    .padding(Spacing.md)
                }
                .buttonStyle(.plain)

                if expanded {
                    Divider()
                        .background(Color.outlineVariant.opacity(0.4))

                    HStack(spacing: Spacing.lg) {
                        if let pts = assignment.pointsPossible, pts > 0 {
                            DetailLabel(
                                icon: "star.fill",
                                text: "\(Int(pts)) pts"
                            )
                        }

                        if let types = assignment.submissionTypes,
                           let first = types.first {
                            DetailLabel(
                                icon: "paperclip",
                                text: first.replacingOccurrences(of: "_", with: " ").capitalized
                            )
                        }

                        Spacer()

                        if let urlString = assignment.htmlUrl,
                           let url = URL(string: urlString) {
                            Link(destination: url) {
                                Label("Open", systemImage: "arrow.up.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(Color.focusBlue)
                            }
                        }
                    }
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.sm)
                }
            }
        }
        .background(Color.surfaceLowest)
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .strokeBorder(Color.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
    }
}

private struct DetailLabel: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 11))
            Text(text)
                .font(.system(size: 12))
        }
        .foregroundStyle(Color.onSurfaceVariant)
    }
}
