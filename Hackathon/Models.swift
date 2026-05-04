//
//  Models.swift
//  Syllabus Survivor
//
//  Codable models for Canvas API + Ollama API + urgency logic.
//

import SwiftUI
import Foundation

// MARK: - Canvas Models

struct Course: Codable, Identifiable, Hashable {
    let id: Int
    let name: String?
    let courseCode: String?

    enum CodingKeys: String, CodingKey {
        case id, name
        case courseCode = "course_code"
    }
}

struct Assignment: Codable, Identifiable, Hashable {
    let id: Int
    let name: String?
    let dueAt: String?
    let pointsPossible: Double?
    let submissionTypes: [String]?
    let htmlUrl: String?

    enum CodingKeys: String, CodingKey {
        case id, name
        case dueAt           = "due_at"
        case pointsPossible  = "points_possible"
        case submissionTypes = "submission_types"
        case htmlUrl         = "html_url"
    }

    var parsedDate: Date? {
        guard let s = dueAt else { return nil }
        return ISO8601DateFormatter().date(from: s)
    }

    var urgency: UrgencyLevel {
        guard let due = parsedDate else { return .none }
        let days = Calendar.current.dateComponents([.day], from: .now, to: due).day ?? 999
        if days < 0  { return .overdue }
        if days <= 2 { return .urgent }
        if days <= 7 { return .soon }
        return .later
    }

    var displayName: String { name ?? "Unnamed Assignment" }
}

// MARK: - Urgency

enum UrgencyLevel: String, Hashable {
    case overdue, urgent, soon, later, none

    var color: Color {
        switch self {
        case .overdue: return .panicRed
        case .urgent:  return .panicRed
        case .soon:    return .cautionAmber
        case .later:   return .growthGreen
        case .none:    return .outline
        }
    }

    var softBackground: Color {
        switch self {
        case .overdue: return .panicRedSoft
        case .urgent:  return .panicRedSoft
        case .soon:    return .cautionAmberSoft
        case .later:   return .growthGreenSoft
        case .none:    return .surfaceMid
        }
    }

    var systemImage: String {
        switch self {
        case .overdue: return "exclamationmark.triangle.fill"
        case .urgent:  return "flame.fill"
        case .soon:    return "clock.fill"
        case .later:   return "checkmark.circle"
        case .none:    return "minus.circle"
        }
    }

    var label: String {
        switch self {
        case .overdue: return "Overdue"
        case .urgent:  return "Urgent"
        case .soon:    return "This week"
        case .later:   return "Upcoming"
        case .none:    return "No date"
        }
    }
}

// MARK: - Ollama API

struct OllamaRequest: Codable {
    let model: String
    let prompt: String
    let stream: Bool
}

struct OllamaResponse: Codable {
    let response: String
}

// MARK: - Canvas Error

struct CanvasErrorResponse: Codable {
    let status: String?
    let errors: [CanvasErrorDetail]?
}

struct CanvasErrorDetail: Codable {
    let message: String
}

// MARK: - Plan Generation Step (for animated loading)

struct PlanStep: Identifiable, Equatable {
    let id = UUID()
    let label: String
    var status: Status

    enum Status: Equatable {
        case pending, active, complete
    }
}
