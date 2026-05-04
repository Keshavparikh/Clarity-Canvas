//
//  PanicGeneratingView.swift
//  Syllabus Survivor
//
//  Full-screen overlay shown while Ollama generates the survival plan.
//  Matches panic_mode_generating.html mockup.
//

import SwiftUI

struct PanicGeneratingView: View {
    @ObservedObject var vm: SyllabusViewModel
    @State private var rotation: Double = 0
    @State private var sparkleScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            // Backdrop blur
            Color.black.opacity(0.4).ignoresSafeArea()

            // Ambient glow
            Circle()
                .fill(Color.focusBlueSoft.opacity(0.4))
                .frame(width: 500, height: 500)
                .blur(radius: 80)
                .ignoresSafeArea()

            VStack(spacing: Spacing.xl) {

                // Spinner with sparkles icon
                ZStack {
                    Circle()
                        .stroke(Color.surfaceHighest.opacity(0.4), lineWidth: 6)
                        .frame(width: 120, height: 120)

                    Circle()
                        .trim(from: 0, to: 0.7)
                        .stroke(
                            Color.focusBlue,
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .frame(width: 120, height: 120)
                        .rotationEffect(.degrees(rotation))

                    Image(systemName: "sparkles")
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundStyle(Color.focusBlue)
                        .scaleEffect(sparkleScale)
                }

                VStack(spacing: Spacing.sm) {
                    Text("Generating survival plan...")
                        .font(AppFont.h1())
                        .foregroundStyle(Color.onSurface)
                        .multilineTextAlignment(.center)

                    Text("Gemma 4 is breaking down your \(vm.selectedCourse?.name ?? "class") workload...")
                        .font(AppFont.bodyLg())
                        .foregroundStyle(Color.onSurfaceVariant)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Spacing.lg)
                }

                // Animated step list
                VStack(spacing: Spacing.sm) {
                    ForEach(vm.planSteps) { step in
                        PanicStepRow(step: step)
                    }
                }
                .padding(.horizontal, Spacing.xl)
                .frame(maxWidth: 380)
            }
            .padding(Spacing.lg)
            .background(
                RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.3), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.2), radius: 32, x: 0, y: 12)
            .padding(Spacing.lg)
        }
        .onAppear {
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                rotation = 360
            }
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                sparkleScale = 1.15
            }
        }
    }
}

private struct PanicStepRow: View {
    let step: PlanStep

    var body: some View {
        HStack(spacing: Spacing.sm) {

            ZStack {
                Circle()
                    .fill(circleColor)
                    .frame(width: 32, height: 32)

                if step.status == .active {
                    ProgressView()
                        .tint(.focusBlue)
                        .scaleEffect(0.7)
                } else if step.status == .complete {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.growthGreen)
                } else {
                    Image(systemName: "circle.dashed")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.outline)
                }
            }

            Text(step.label)
                .font(AppFont.bodyMd())
                .foregroundStyle(textColor)
                .fontWeight(step.status == .active ? .semibold : .regular)

            Spacer()
        }
        .padding(Spacing.sm)
        .background(Color.surfaceLowest.opacity(step.status == .pending ? 0.5 : 1.0))
        .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                .strokeBorder(borderColor, lineWidth: step.status == .active ? 1 : 0.5)
        )
        .shadow(
            color: step.status == .active ? Color.focusBlueDim.opacity(0.4) : .clear,
            radius: 12, x: 0, y: 0
        )
        .opacity(step.status == .pending ? 0.6 : 1.0)
        .animation(.easeInOut(duration: 0.3), value: step.status)
    }

    private var circleColor: Color {
        switch step.status {
        case .complete: return .growthGreenSoft
        case .active:   return .focusBlueSoft
        case .pending:  return .surfaceHighest
        }
    }

    private var textColor: Color {
        switch step.status {
        case .complete: return .onSurface
        case .active:   return .focusBlue
        case .pending:  return .onSurfaceVariant
        }
    }

    private var borderColor: Color {
        switch step.status {
        case .active: return .focusBlueDim
        default:      return .outlineVariant.opacity(0.5)
        }
    }
}
