//
//  AuthenticatingView.swift
//  Syllabus Survivor
//

// Shown briefly during the demo login flow.
//

import SwiftUI

struct AuthenticatingView: View {
    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.surfaceBase, Color.surfaceHighest],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: Spacing.xl) {
                Spacer()

                // Logo
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundStyle(Color.focusBlue)

                // Animated progress ring
                ZStack {
                    Circle()
                        .stroke(Color.surfaceHighest, lineWidth: 6)
                        .frame(width: 96, height: 96)

                    Circle()
                        .trim(from: 0, to: 0.65)
                        .stroke(
                            Color.growthGreen,
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .frame(width: 96, height: 96)
                        .rotationEffect(.degrees(rotation))

                    Image(systemName: "lock.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(Color.focusBlue)
                }
                .onAppear {
                    withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                        rotation = 360
                    }
                }

                VStack(spacing: Spacing.sm) {
                    Text("Authenticating with Canvas...")
                        .font(AppFont.h2())
                        .foregroundStyle(Color.onSurface)

                    Text("Establishing a secure connection to your student account.")
                        .font(AppFont.bodyMd())
                        .foregroundStyle(Color.onSurfaceVariant)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Spacing.xl)
                }

                Spacer()

                // System status
                VStack(spacing: Spacing.xs) {
                    Rectangle()
                        .fill(Color.outlineVariant.opacity(0.5))
                        .frame(width: 240, height: 0.5)
                        .padding(.bottom, Spacing.sm)

                    SectionLabel(text: "System Status", color: .outline)

                    HStack(spacing: Spacing.xs) {
                        Circle()
                            .fill(Color.growthGreen)
                            .frame(width: 8, height: 8)
                        Text("Backend connection established")
                            .font(.system(size: 13))
                            .foregroundStyle(Color.onSurfaceVariant)
                    }
                }
                .padding(.bottom, Spacing.xl)
            }
        }
    }
}
