//
//  EmptyState\.swift
//  Syllabus Survivor
//
//  Empty state for when no assignments are found.
//

import SwiftUI

struct EmptyStateView: View {
    let courseName: String?
    let onRefresh: () -> Void

    var body: some View {
        VStack(spacing: Spacing.lg) {
            // Icon container
            ZStack {
                Circle()
                    .fill(Color.focusBlueSoft)
                    .frame(width: 96, height: 96)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(Color.focusBlue)
            }

            VStack(spacing: Spacing.sm) {
                Text("No upcoming assignments")
                    .font(AppFont.h2())
                    .foregroundStyle(Color.onSurface)

                Text(courseName.map { "\($0) is all caught up — enjoy the break, or pick another class above." }
                     ?? "Pick a class above to see deadlines.")
                    .font(AppFont.bodyMd())
                    .foregroundStyle(Color.onSurfaceVariant)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.lg)
            }

            Button(action: onRefresh) {
                Text("Refresh data")
                    .font(.system(size: 13, weight: .semibold))
                    .tracking(0.6)
                    .textCase(.uppercase)
                    .foregroundStyle(.white)
                    .padding(.horizontal, Spacing.lg)
                    .padding(.vertical, Spacing.sm)
                    .background(Color.focusBlue)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
            }
        }
        .padding(Spacing.xl)
        .frame(maxWidth: .infinity)
        .cardLevel1()
        .padding(.horizontal, Spacing.containerPadding)
    }
}
