//
//  DashboardView.swift
//  Syllabus Survivor
//
//  Main authenticated dashboard. Wires together courses, assignments, panic flow.
//

import SwiftUI

struct DashboardView: View {
    @ObservedObject var vm: SyllabusViewModel
    @State private var showPlanSheet = false
    @State private var showLogoutConfirm = false

    var body: some View {
        ZStack(alignment: .bottom) {

            // Background
            Color.surfaceBase.ignoresSafeArea()

            // Main content
            content

            // Floating panic button
            if !vm.courses.isEmpty && !vm.assignments.isEmpty {
                PanicButton(vm: vm) {
                    if vm.panicComplete {
                        showPlanSheet = true
                    } else {
                        Task {
                            await vm.triggerPanicMode()
                            if vm.panicComplete {
                                // Small delay so user sees the green "view plan" state
                                try? await Task.sleep(nanoseconds: 600_000_000)
                                showPlanSheet = true
                            }
                        }
                    }
                }
                .padding(.horizontal, Spacing.containerPadding)
                .padding(.bottom, Spacing.md)
            }

            // Full-screen panic generating overlay
            if vm.isPanicking {
                PanicGeneratingView(vm: vm)
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .navigationTitle("Syllabus Survivor")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    showLogoutConfirm = true
                } label: {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .fontWeight(.medium)
                }
                .foregroundStyle(Color.onSurfaceVariant)
            }

            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    Task { await vm.fetchCourses() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .fontWeight(.medium)
                }
                .disabled(vm.isLoadingCourses)
                .foregroundStyle(Color.onSurface)
            }
        }
        .confirmationDialog(
            "Sign out?",
            isPresented: $showLogoutConfirm,
            titleVisibility: .visible
        ) {
            Button("Sign Out", role: .destructive) { vm.logout() }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $showPlanSheet) {
            SurvivalPlanSheet(vm: vm)
        }
        .animation(.easeInOut(duration: 0.3), value: vm.isPanicking)
    }

    // MARK: Content

    @ViewBuilder
    private var content: some View {
        if vm.isLoadingCourses && vm.courses.isEmpty {
            VStack(spacing: Spacing.md) {
                ProgressView().scaleEffect(1.2)
                Text("Loading your classes...")
                    .font(AppFont.bodyMd())
                    .foregroundStyle(Color.onSurfaceVariant)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

        } else if let error = vm.errorMessage, vm.courses.isEmpty {
            VStack(spacing: Spacing.lg) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(Color.cautionAmber)
                Text(error)
                    .font(AppFont.bodyMd())
                    .foregroundStyle(Color.onSurfaceVariant)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.xl)
                Button {
                    Task { await vm.fetchCourses() }
                } label: {
                    Text("Try Again")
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
            .frame(maxWidth: .infinity, maxHeight: .infinity)

        } else {
            ScrollView {
                VStack(spacing: Spacing.lg) {

                    // Stats banner
                    if !vm.assignments.isEmpty {
                        StatsBanner(vm: vm)
                            .padding(.horizontal, Spacing.containerPadding)
                            .padding(.top, Spacing.xs)
                    }

                    // Course chips
                    CoursePicker(vm: vm)

                    // Assignments
                    Group {
                        if vm.isLoadingAssignments {
                            VStack(spacing: Spacing.sm) {
                                ProgressView()
                                Text("Loading assignments...")
                                    .font(.system(size: 13))
                                    .foregroundStyle(Color.onSurfaceVariant)
                            }
                            .padding(.vertical, Spacing.xl)
                        } else if vm.assignments.isEmpty {
                            EmptyStateView(courseName: vm.selectedCourse?.name) {
                                Task {
                                    if let id = vm.selectedCourse?.id {
                                        await vm.fetchAssignments(for: id)
                                    }
                                }
                            }
                        } else {
                            VStack(alignment: .leading, spacing: Spacing.sm) {
                                SectionLabel(text: "Upcoming deadlines")
                                    .padding(.horizontal, Spacing.containerPadding)

                                LazyVStack(spacing: Spacing.xs) {
                                    ForEach(vm.assignments) { a in
                                        AssignmentRow(assignment: a)
                                    }
                                }
                                .padding(.horizontal, Spacing.containerPadding)
                            }
                        }
                    }

                    // AI plan preview
                    if !vm.aiGeneratedPlan.isEmpty {
                        AIPlanPreview(vm: vm) {
                            showPlanSheet = true
                        }
                        .padding(.horizontal, Spacing.containerPadding)
                    }

                    Spacer().frame(height: 120) // panic button clearance
                }
                .padding(.top, Spacing.xs)
            }
            .refreshable {
                if let id = vm.selectedCourse?.id {
                    await vm.fetchAssignments(for: id)
                }
            }
        }
    }
}
