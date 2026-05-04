//
//  PanicButton.swift
//  Syllabus Survivor
//
//  Floating action button with persistent red glow (per design spec).
//

import SwiftUI

struct PanicButton: View {
    @ObservedObject var vm: SyllabusViewModel
    let onTap: () -> Void

    @State private var pulse: CGFloat = 1.0

    private var label: String {
        if vm.isPanicking          { return "Generating survival plan..." }
        if vm.panicComplete        { return "View AI Survival Plan" }
        return "I'm Overwhelmed — Panic Mode"
    }

    private var icon: String {
        if vm.isPanicking   { return "" } // ProgressView replaces it
        if vm.panicComplete { return "sparkles" }
        return "exclamationmark.triangle.fill"
    }

    private var bg: Color {
        if vm.panicComplete { return .growthGreen }
        if vm.isPanicking   { return .outline }
        return .panicRed
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                if vm.isPanicking {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.85)
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .bold))
                }

                Text(label)
                    .font(.system(size: 15, weight: .bold))
                    .tracking(0.3)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(bg)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            .shadow(
                color: bg.opacity(0.45),
                radius: pulse * 16,
                x: 0,
                y: 6
            )
        }
        .disabled(vm.isPanicking || vm.assignments.isEmpty)
        .onAppear {
            // Pulsing red glow when idle (per design spec)
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                pulse = 1.4
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: vm.isPanicking)
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: vm.panicComplete)
    }
}
