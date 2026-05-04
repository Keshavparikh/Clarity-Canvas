//
//  StatsBanner.swift
//  Syllabus Survivor
//

import SwiftUI

struct StatsBanner: View {
    @ObservedObject var vm: SyllabusViewModel

    var body: some View {
        HStack(spacing: Spacing.sm) {
            StatCard(
                value: vm.totalCount,
                label: "Total",
                icon: "list.bullet.clipboard",
                color: .focusBlue
            )
            StatCard(
                value: vm.urgentCount,
                label: "Urgent",
                icon: "flame.fill",
                color: vm.urgentCount > 0 ? .panicRed : .outline
            )
            StatCard(
                value: vm.overdueCount,
                label: "Overdue",
                icon: "exclamationmark.triangle.fill",
                color: vm.overdueCount > 0 ? .panicRed : .outline
            )
        }
    }
}

struct StatCard: View {
    let value: Int
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(color)
                Spacer()
            }

            Text("\(value)")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.primary)

            Text(label.uppercased())
                .font(AppFont.labelCaps())
                .tracking(0.6)
                .foregroundStyle(Color.onSurfaceVariant)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardLevel1(cornerRadius: Radius.lg)
    }
}
