//
//  DateHelpers.swift
//  Syllabus Survivor
//

import Foundation

enum DateHelpers {

    /// Parses an ISO 8601 string and returns a "Medium date — Short time" formatted string.
    static func formatDueDate(_ s: String?) -> String {
        guard let s = s else { return "No due date" }
        let iso = ISO8601DateFormatter()
        guard let date = iso.date(from: s) else { return s }
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: date)
    }

    /// Returns a human-readable "Due in Nd" / "Due today" / "Nd overdue" string.
    static func daysUntil(_ s: String?) -> String {
        guard let s = s,
              let date = ISO8601DateFormatter().date(from: s) else { return "" }
        let days = Calendar.current.dateComponents([.day], from: .now, to: date).day ?? 0
        if days < 0  { return "\(abs(days))d overdue" }
        if days == 0 { return "Due today" }
        if days == 1 { return "Due tomorrow" }
        return "Due in \(days)d"
    }
}
