//
//  SyllabusViewModel.swift
//  Syllabus Survivor
//

import SwiftUI
import Foundation
import Combine

@MainActor
final class SyllabusViewModel: ObservableObject {

    // MARK: - Published State

    @Published var courses: [Course]          = []
    @Published var assignments: [Assignment]  = []
    @Published var selectedCourse: Course?
    @Published var aiGeneratedPlan: String    = ""

    @Published var isAuthenticating: Bool     = false
    @Published var isLoadingCourses: Bool     = false
    @Published var isLoadingAssignments: Bool = false
    @Published var isPanicking: Bool          = false
    @Published var panicComplete: Bool        = false
    @Published var planSteps: [PlanStep]      = []

    @Published var errorMessage: String?
    @Published var loginError: String?

    @Published var isAuthenticated: Bool = false

    // MARK: - Services

    private let canvas = CanvasService()
    private let ollama = OllamaService()

    // MARK: - Computed Helpers

    var totalCount: Int  { assignments.count }
    var urgentCount: Int { assignments.filter { $0.urgency == .urgent || $0.urgency == .overdue }.count }
    var overdueCount: Int { assignments.filter { $0.urgency == .overdue }.count }

    // MARK: - Init

    init() {
        // Use the consistent key "is_demo_logged_in"
        if UserDefaults.standard.bool(forKey: "is_demo_logged_in") {
            isAuthenticated = true
        }
    }

    // MARK: - Auth
    /// "Demo" login that fakes a network call, persists state, and triggers Canvas fetch.
    /// Email/password aren't validated — this is the hackathon pitch flow.
    func demoLogin(email: String, password: String) async {
        loginError = nil

        guard !email.isEmpty, !password.isEmpty else {
            loginError = "Please enter both email and password."
            return
        }
        guard email.contains("@") else {
            loginError = "Please enter a valid email address."
            return
        }

        isAuthenticating = true
        // Simulate network delay for the auth screen
        try? await Task.sleep(nanoseconds: 1_500_000_000)

        UserDefaults.standard.set(true, forKey: "is_demo_logged_in")
        isAuthenticated = true
        isAuthenticating = false

        // Kick off course fetch immediately after login
        await fetchCourses()
    }

    func logout() {
        UserDefaults.standard.set(false, forKey: "is_demo_logged_in")
        isAuthenticated     = false
        courses             = []
        assignments         = []
        selectedCourse      = nil
        aiGeneratedPlan     = ""
        panicComplete       = false
        errorMessage        = nil
    }

    // MARK: - Canvas

    func fetchCourses() async {
        isLoadingCourses = true
        errorMessage     = nil

        do {
            let fetched = try await canvas.fetchCourses()
            self.courses = fetched
            
            if let first = fetched.first {
                self.selectedCourse = first
                await fetchAssignments(for: first.id)
            } else {
                self.errorMessage = "No active courses found in your Canvas account."
            }
        } catch let e as CanvasError {
            self.errorMessage = e.errorDescription
        } catch {
            self.autofillErrorMessage(error)
        }

        isLoadingCourses = false
    }

    private func autofillErrorMessage(_ error: Error) {
        self.errorMessage = "Unexpected error: \(error.localizedDescription)"
    }

    func fetchAssignments(for courseId: Int) async {
        isLoadingAssignments = true
        aiGeneratedPlan      = ""
        panicComplete        = false

        do {
            let fetched = try await canvas.fetchAssignments(courseId: courseId)
            self.assignments = fetched
        } catch {
            self.errorMessage = "Failed to load assignments. Pull to // Refresh."
        }

        isLoadingAssignments = false
    }

    func select(course: Course) async {
        guard course.id != selectedCourse?.id else { return }
        selectedCourse = course
        aiGeneratedPlan = ""
        panicComplete   = false
        await fetchAssignments(for: course.id)
    }

    // MARK: - Panic Mode

    func triggerPanicMode() async {
        guard !assignments.isEmpty else { return }

        isPanicking   = true
        panicComplete = false
        errorMessage  = nil

        // Animate the loading steps
        planSteps = [
            PlanStep(label: "Fetching Canvas deadlines...",   status: .complete),
            PlanStep(label: "Prioritizing urgent tasks...",   status: .active),
            PlanStep(label: "Formatting micro-goals...",      status: .pending),
        ]

        // Step 2 active for visual rhythm during the long Ollama call
        let stepAdvance = Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
        }

        do {
            let plan = try await ollama.generatePanicPlan(
                for: assignments,
                courseName: selectedCourse?.name ?? "your class"
            )
            aiGeneratedPlan = plan

            // Mark all complete
            stepAdvance.cancel()
            planSteps = planSteps.map {
                var s = $0
                s.status = .complete
                return s
            }

            // Brief pause so user sees "all complete"
            try? await Task.sleep(nanoseconds: 400_000_000)
            panicComplete = true
        } catch let e as OllamaError {
            errorMessage = e.errorDescription
            stepAdvance.cancel()
        } catch {
            errorMessage = "Couldn't generate a plan. Make well running."
            stepAdvance.cancel()
        }

        isPanicking = false
    }
}

