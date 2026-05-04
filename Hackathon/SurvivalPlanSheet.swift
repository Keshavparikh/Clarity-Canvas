//
//  SurvivalPlanSheet.swift
//  Syllabus Survivor
//
//  Bottom sheet displaying the AI-generated 3-day plan as a timeline.
//  Matches ai_survival_plan.html mockup.
//

import SwiftUI

// MARK: - Plan Parser

struct ParsedDay: Identifiable {
    let id = UUID()
    let dayNumber: Int
    let title: String
    var tasks: [ParsedTask]
}

struct ParsedTask: Identifiable {
    let id = UUID()
    let timeSlot: String     // "AM", "PM", "Eve"
    let timeRange: String?   // optional "9:00 - 9:30"
    let description: String
}

enum PlanParser {

    /// Parses Ollama's free-form bulleted plan into structured days/tasks.
    /// Falls back gracefully — anything we can't classify becomes a "general" task on Day 1.
    static func parse(_ raw: String) -> (days: [ParsedDay], motivation: String?) {
        let lines = raw
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        var days: [Int: ParsedDay] = [:]
        var currentDay = 1
        var motivation: String? = nil

        for line in lines {
            let lower = line.lowercased()

            // Detect day markers
            if lower.contains("day 1") {
                currentDay = 1
            } else if lower.contains("day 2") {
                currentDay = 2
            } else if lower.contains("day 3") {
                currentDay = 3
            }

            // Detect time slot
            var slot = "Task"
            if lower.contains("morning") || lower.contains(" am ") || lower.hasPrefix("am") {
                slot = "AM"
            } else if lower.contains("afternoon") || lower.contains(" pm ") || lower.hasPrefix("pm") {
                slot = "PM"
            } else if lower.contains("evening") || lower.contains(" eve") {
                slot = "Eve"
            }

            // Strip bullet prefix
            var cleaned = line
            for prefix in ["•", "-", "*", "·"] {
                if cleaned.hasPrefix(prefix) {
                    cleaned = String(cleaned.dropFirst()).trimmingCharacters(in: .whitespaces)
                    break
                }
            }

            // Skip pure header lines like "Day 1:"
            if cleaned.lowercased().hasPrefix("day ") && cleaned.contains(":") && cleaned.count < 30 {
                continue
            }

            // Detect motivation (last line, doesn't look task-like)
            if line == lines.last,
               !lower.contains("day") && slot == "Task" && !cleaned.contains("(") {
                motivation = cleaned
                continue
            }

            // Extract optional time range like (9:00 - 9:30)
            var timeRange: String? = nil
            if let parens = cleaned.range(of: "\\([^)]+\\)", options: .regularExpression) {
                timeRange = String(cleaned[parens]).trimmingCharacters(in: CharacterSet(charactersIn: "()"))
            }

            let task = ParsedTask(
                timeSlot: slot,
                timeRange: timeRange,
                description: cleaned
            )

            if days[currentDay] == nil {
                days[currentDay] = ParsedDay(
                    dayNumber: currentDay,
                    title: dayTitle(currentDay),
                    tasks: []
                )
            }
            days[currentDay]?.tasks.append(task)
        }

        // Ensure at least Day 1 exists if we got any tasks
        return (days.values.sorted { $0.dayNumber < $1.dayNumber }, motivation)
    }

    private static func dayTitle(_ n: Int) -> String {
        switch n {
        case 1: return "Day 1: Triage & Quick Wins"
        case 2: return "Day 2: Deep Work"
        case 3: return "Day 3: Polish & Submit"
        default: return "Day \(n)"
        }
    }
}

// MARK: - Sheet

struct SurvivalPlanSheet: View {
    @ObservedObject var vm: SyllabusViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var parsed: (days: [ParsedDay], motivation: String?) = ([], nil)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    heroSection
                        .padding(.horizontal, Spacing.containerPadding)
                        .padding(.top, Spacing.lg)

                    timelineSection
                        .padding(.horizontal, Spacing.containerPadding)
                        .padding(.top, Spacing.xl)

                    if let motivation = parsed.motivation {
                        motivationFooter(motivation)
                            .padding(.horizontal, Spacing.containerPadding)
                            .padding(.top, Spacing.xl)
                    }

                    Spacer().frame(height: Spacing.xl * 2)
                }
            }
            .background(Color.surfaceBase.ignoresSafeArea())
            .navigationTitle("AI Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        Task {
                            dismiss()
                            try? await Task.sleep(nanoseconds: 350_000_000)
                            await vm.triggerPanicMode()
                        }
                    } label: {
                        Label("Regenerate", systemImage: "arrow.clockwise")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.focusBlue)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.xs)
                        .background(Color.focusBlue)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Radius.xl)
        .onAppear {
            parsed = PlanParser.parse(vm.aiGeneratedPlan)
        }
    }

    // MARK: Hero

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionLabel(text: vm.selectedCourse?.name ?? "Your class", color: .focusBlue)

            Text("Your Survival Plan")
                .font(AppFont.h1())
                .foregroundStyle(Color.onSurface)

            Text("3-day micro-schedule to catch up without burning out.")
                .font(AppFont.bodyMd())
                .foregroundStyle(Color.onSurfaceVariant)
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                    .fill(.regularMaterial)
                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                    .fill(Color.focusBlueSoft.opacity(0.3))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .strokeBorder(Color.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
        .shadow(color: Color.focusBlue.opacity(0.05), radius: 24, x: 0, y: 8)
    }

    // MARK: Timeline

    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            ForEach(Array(parsed.days.enumerated()), id: \.element.id) { idx, day in
                DayBlock(day: day, isFirst: idx == 0)
            }
        }
    }

    // MARK: Footer

    private func motivationFooter(_ text: String) -> some View {
        VStack(spacing: Spacing.sm) {
            Rectangle()
                .fill(Color.outlineVariant.opacity(0.4))
                .frame(height: 0.5)
                .padding(.bottom, Spacing.sm)

            Text("\u{201C}\(text)\u{201D}")
                .font(.system(size: 18, weight: .regular).italic())
                .foregroundStyle(Color.onSurfaceVariant)
                .multilineTextAlignment(.center)
        }
        .padding(.top, Spacing.md)
    }
}

// MARK: - Day Block (timeline node + tasks)

private struct DayBlock: View {
    let day: ParsedDay
    let isFirst: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {

            // Timeline column
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(Color.surfaceBase)
                        .frame(width: 18, height: 18)
                    Circle()
                        .fill(isFirst ? Color.focusBlue : Color.outlineVariant)
                        .frame(width: 12, height: 12)
                    if !isFirst {
                        Circle()
                            .fill(Color.surfaceBase)
                            .frame(width: 6, height: 6)
                    }
                }
                .padding(.top, 4)

                Rectangle()
                    .fill(Color.outlineVariant.opacity(0.5))
                    .frame(width: 1)
                    .padding(.top, 2)
            }

            // Day content
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(day.title)
                    .font(AppFont.h2())
                    .foregroundStyle(isFirst ? Color.onSurface : Color.onSurfaceVariant)

                VStack(spacing: Spacing.xs) {
                    ForEach(day.tasks) { task in
                        TaskRow(task: task, dim: !isFirst)
                    }
                }
            }
        }
    }
}

private struct TaskRow: View {
    let task: ParsedTask
    let dim: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            // Vertical accent bar
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(barColor)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(task.timeSlot.uppercased())
                        .font(AppFont.labelCaps())
                        .tracking(0.6)
                        .foregroundStyle(slotColor)

                    if let range = task.timeRange {
                        Text("(\(range))")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.onSurfaceVariant)
                    }
                }

                Text(task.description)
                    .font(AppFont.bodyMd())
                    .foregroundStyle(Color.onSurface)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.surfaceLowest)
        .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                .strokeBorder(Color.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
        .opacity(dim ? 0.7 : 1.0)
    }

    private var barColor: Color {
        if dim { return .outlineVariant }
        switch task.timeSlot {
        case "AM":  return .focusBlue
        case "PM":  return .focusBlue
        case "Eve": return .outline
        default:    return .focusBlueDim
        }
    }

    private var slotColor: Color {
        if dim { return .onSurfaceVariant }
        return .focusBlue
    }
}
