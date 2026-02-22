import Foundation

// MARK: - Claude API Service

/// Handles raw HTTP communication with the Claude API.
/// Since there is no official Swift SDK, we use URLSession directly.
actor ClaudeAPIService {
    private let apiKey: String
    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let model = "claude-opus-4-6"
    private let apiVersion = "2023-06-01"
    private let session: URLSession

    init(apiKey: String) {
        self.apiKey = apiKey
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 120
        self.session = URLSession(configuration: config)
    }

    // MARK: - Core API Call

    func sendMessage(
        system: String? = nil,
        messages: [[String: Any]],
        maxTokens: Int = 4096,
        thinking: Bool = true
    ) async throws -> ClaudeResponse {
        var body: [String: Any] = [
            "model": model,
            "max_tokens": maxTokens,
            "messages": messages
        ]

        if thinking {
            body["thinking"] = ["type": "adaptive"]
        }

        if let system = system {
            body["system"] = system
        }

        let data = try JSONSerialization.data(withJSONObject: body)

        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue(apiVersion, forHTTPHeaderField: "anthropic-version")
        request.httpBody = data

        let (responseData, httpResponse) = try await session.data(for: request)

        guard let http = httpResponse as? HTTPURLResponse else {
            throw ClaudeAPIError.invalidResponse
        }

        guard http.statusCode == 200 else {
            let errorBody = String(data: responseData, encoding: .utf8) ?? "Unknown error"
            throw ClaudeAPIError.httpError(statusCode: http.statusCode, message: errorBody)
        }

        return try JSONDecoder().decode(ClaudeResponse.self, from: responseData)
    }

    // MARK: - Convenience Methods

    func chat(systemPrompt: String, userMessage: String) async throws -> String {
        let messages: [[String: Any]] = [
            ["role": "user", "content": userMessage]
        ]

        let response = try await sendMessage(
            system: systemPrompt,
            messages: messages
        )

        return response.textContent
    }

    func chatWithHistory(
        systemPrompt: String,
        conversationHistory: [[String: Any]]
    ) async throws -> String {
        let response = try await sendMessage(
            system: systemPrompt,
            messages: conversationHistory
        )
        return response.textContent
    }

    /// Sends a message and parses the response as JSON of the given type.
    func chatAndParse<T: Decodable>(
        systemPrompt: String,
        userMessage: String,
        as type: T.Type
    ) async throws -> T {
        let jsonSystemPrompt = """
        \(systemPrompt)

        IMPORTANT: You must respond ONLY with valid JSON matching the requested schema. \
        Do not include any markdown formatting, code fences, or explanatory text outside the JSON.
        """

        let text = try await chat(systemPrompt: jsonSystemPrompt, userMessage: userMessage)

        // Strip potential markdown code fences
        let cleaned = text
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = cleaned.data(using: .utf8) else {
            throw ClaudeAPIError.parseError("Could not convert response to data")
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw ClaudeAPIError.parseError("JSON decode failed: \(error.localizedDescription)\nRaw: \(cleaned.prefix(500))")
        }
    }
}

// MARK: - Response Models

struct ClaudeResponse: Decodable {
    let id: String
    let type: String
    let role: String
    let content: [ContentBlock]
    let stopReason: String?
    let usage: Usage?

    enum CodingKeys: String, CodingKey {
        case id, type, role, content
        case stopReason = "stop_reason"
        case usage
    }

    var textContent: String {
        content
            .compactMap { block -> String? in
                if case .text(let text) = block { return text }
                return nil
            }
            .joined(separator: "\n")
    }
}

enum ContentBlock: Decodable {
    case text(String)
    case thinking(String)
    case other

    enum CodingKeys: String, CodingKey {
        case type, text, thinking
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)

        switch type {
        case "text":
            let text = try container.decode(String.self, forKey: .text)
            self = .text(text)
        case "thinking":
            let thinking = try container.decode(String.self, forKey: .thinking)
            self = .thinking(thinking)
        default:
            self = .other
        }
    }
}

struct Usage: Decodable {
    let inputTokens: Int
    let outputTokens: Int

    enum CodingKeys: String, CodingKey {
        case inputTokens = "input_tokens"
        case outputTokens = "output_tokens"
    }
}

// MARK: - Errors

enum ClaudeAPIError: LocalizedError {
    case invalidResponse
    case httpError(statusCode: Int, message: String)
    case parseError(String)
    case noAPIKey

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from Claude API"
        case .httpError(let code, let message):
            return "HTTP \(code): \(message)"
        case .parseError(let detail):
            return "Failed to parse response: \(detail)"
        case .noAPIKey:
            return "No API key configured. Add your Anthropic API key in Settings."
        }
    }
}
