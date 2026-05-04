//
//  AIPlanPreview.swift
//  Syllabus Survivor
//

import SwiftUI

struct AIPlanPreview: View {
    @ObservedObject var vm: SyllabusViewModel
    let onExpand: () -> Void

    private var previewLines: [String] {
        vm.aiGeneratedPlan
            .components(separatedBy: "\n")
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .prefix(3)
            .map { $0 }
    }

    private var totalLines: Int {
        vm.aiGeneratedPlan
            .components(separatedBy: "\n")
            .filter { !$0.isEmpty }
            .count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(Color.focusBlue)
                Text("AI Survival Plan")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.focusBlue)
                Spacer()
                Button(action: onExpand) {
                    HStack(spacing: 4) {
                        Text("See full plan")
                        Image(systemName: "arrow.up.right")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.focusBlue)
                }
            }

            ForEach(previewLines, id: \.self) { line in
                Text(line)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.onSurfaceVariant)
                    .lineLimit(2)
            }

            if previewLines.count < totalLines {
                Text("+ \(totalLines - previewLines.count) more steps...")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.outline)
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.focusBlueSoft.opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .strokeBorder(Color.focusBlueDim.opacity(0.7), lineWidth: 0.5)
        )
    }
}
