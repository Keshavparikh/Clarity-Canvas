//
//  Services.swift
//  Syllability Survivor
//
//  Network services for Canvas LMS and Ollama (gemma4:26b).
//  Hardcoded API token per the hackathon scope.
//

import Foundation

// MARK: - Configuration

enum AppConfig {
    /// Hardcoded Canvas API token for the IMSA.ai Hackathon demo.
    /// In production: store in Keychain after OAuth flow.
    static let canvasToken = "14018~3LyU9EZDEND7L2mxVRCfGWBLxWAv7Yw6h4ayV6rnEN832xMx6XXLrRvzYnKuULTT"
    static let canvasBaseURL = "https://imsa.instructure.com/api/v1"
    static let ollamaURL     = "http://localhost:11434/api/generate"
    static let ollamaModel   = "gemma4:26b"
}

// MARK: - Canvas Errors

enum CanvasError: LocalizedError {
    case invalidURL
    case authFailed(String)
    case decodeFailed(String)
    case networkFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:                   return "Could not build Canvas URL."
        case .authFailed(let msg):          return "Canvas auth failed: \(msg)"
        case .decodeFailed(let msg):        return "Failed to decode Canvas response: \(msg)"
        case .networkFailed(let msg):       return "Network error: \(msg)"
        }
    }
}

// MARK: - Canvas Service

actor CanvasService {

    /// Returns active courses (filtered for academic relevance).
    func fetchCourses() async throws -> [Course] {
        guard let url = URL(string: "\(AppConfig.canvasBaseURL)/courses?enrollment_base=active&per_page=30")
        else { throw CanvasError.invalidURL }

        var req = URLRequest(url: url)
        req.setValue("Bearer \(AppConfig.canvasToken)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 20

        let (data, _): (Data, URLResponse)
        do {
            (data, _) = try await URLSession.shared.data(for: req)
        } catch {
            throw CanvasError.networkFailed(error.localizedDescription)
        }

        let decoded: [Course]
        do {
            decoded = try JSONDecoder().decode([Course].self, from: data)
        } catch {
            throw CanvasError.decodeFailed(error.localizedDescription)
        }

        return decoded
    }

    /// Returns assignments for a given course, sorted by due date, with overdue (>3 days) filtered out.
    func fetchAssignments(courseId: Int) async throws -> [Assignment] {
        guard let url = URL(string:
            "\(AppConfig.canvasBaseURL)/courses/\(courseId)/assignments?per_page=20&order_by=due_at"
        ) else { throw CanvasError.invalidURL }

        var req = URLRequest(url: url)
        req.setValue("Bearer \(AppConfig.canvasToken)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 20

        let (data, _): (Data, URLResponse)
        do {
            (data, _) = try await URLSession.shared.data(for: req)
        } catch {
            throw CanvasError.networkFailed(error.localizedDescription)
        }

        let decoded: [Assignment]
        do {
            decoded = try JSONDecoder().decode([Assignment].self, from: data)
        } catch {
            throw CanvasError.decodeFailed(error.localizedDescription)
        }

        // Show assignments due in the future, plus those up to 3 days overdue
        let cutoff = Date().addingTimeInterval(-8640    * 3)
        return decoded
            .filter { a in
                guard let date = a.parsedDate else { return true }
                return date > cutoff
            }
            .sorted {
                guard let a = $0.parsedDate, let b = $1.parsedDate
                else { return $0.parsedDate != nil }
                return a < b
            }
    }
}

// MARK: - Ollama Service

enum OllamaError: LocalizedError {
    case notRunning
    case decodeFailed
    case modelMissing(String)

    var errorDescription: String? {
        switch self {
        case .notRunning:           return "OLLama isn't reachable. Run `ollama serve` in Terminal."
        case .decodeFailed:         return "Couldn't parse the AI response."
        case .modelMissing(let m):  return "Model \(m) is missing. Run `ollama pull \(m)`."
        }
    }
}

actor OllamaService {

    func generatePanicPlan(for assignments: [Assignment], courseName: String) async throws -> String {
        let list = assignments.prefix(5).compactMap { a -> String in
            let due = formatDate(a.dueAt)
            return "\(a.displayName) (due: \(due))"
        }.joined(separator: "\n• ")

        let prompt = """
        You are an expert executive functioning coach for high school students at IMSA.
        The student is overwhelmed and just pressed the Panic Button for \(courseName).
        Here are their upcoming assignments:
        • \(list)

        Create a prioritized, highly structured 3-day micro-schedule to get them back on track.
        Rules:
        - Break EVERY task into specific 30-minute work chunks
        - Label each chunk: Day 1 Morning / Day 1 Afternoon / Day 1 Evening / Day 2 Morning / etc.
        - Start with the most urgent items
        - Be specific (e.g. "Write introduction paragraph" not just "work on essay")
        - Be encouraging but concise
        - Use ONLY bullet points (• symbol), no markdown headers, no bold text
        - End with one short motivational sentence
        """

        let body = OllamaRequest(model: AppConfig.ollamaModel, prompt: prompt, stream: false)

        guard let url = URL(string: AppConfig.ollamaURL) else {
            throw OllamaError.notRunning
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(body)
        req.timeoutInterval = 180   // gemma4:26b can be slow on first run

        let (data, _): (Data, URLResponse)
        do {
            (data, _) = try await URLSession.shared.data(for: req)
        } catch {
            throw OllamaError.notRunning
        }

        guard let result = try? JSONDecoder().decode(OllamaResponse.self, from: data) else {
            // Check if Ollama returned an error like "model not found"
            if let raw = String(data: data, encoding: .utf8),
               raw.lowercased().contains("model") && raw.lowercased().contains("not found") {
                throw OllamaError.modelMissing(AppConfig.ollamaModel)
            }
            throw OllamaError.decodeFailed
        }

        return result.response
    }

    private func formatDate(_ s: String?) -> String {
        guard let s = s else { return "no date" }
        let iso = ISO8601DateFormatter()
        if let date = iso.date(from: s) {
            let f = DateFormatter()
            f.dateStyle = .medium
            return f.string(from: date)
        }
        return s
    }
}

