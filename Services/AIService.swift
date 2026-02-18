import Foundation

class AIService {
    static let shared = AIService()

    private let apiKey = ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"] ?? ""

    func generateDescription(for note: Note) async -> String {
        guard !apiKey.isEmpty else {
            return "AI service not configured. Please set ANTHROPIC_API_KEY environment variable."
        }

        let prompt = """
        Generate a brief description of the following note in less than 5 sentences. \
        Be concise and capture the main idea:

        Title: \(note.title)
        Content: \(note.content)

        Description:
        """

        do {
            let description = try await callClaudeAPI(prompt: prompt)
            return description
        } catch {
            return "Error generating description: \(error.localizedDescription)"
        }
    }

    private func callClaudeAPI(prompt: String) async throws -> String {
        let url = URL(string: "https://api.anthropic.com/v1/messages")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")

        let payload: [String: Any] = [
            "model": "claude-3-5-sonnet-20241022",
            "max_tokens": 200,
            "messages": [
                [
                    "role": "user",
                    "content": prompt
                ]
            ]
        ]

        let jsonData = try JSONSerialization.data(withJSONObject: payload)
        request.httpBody = jsonData

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw NSError(domain: "AIService", code: -1, userInfo: [NSLocalizedDescriptionKey: "API request failed"])
        }

        if let jsonResponse = try JSONSerialization.jsonObject(with: data) as? [String: Any],
           let content = jsonResponse["content"] as? [[String: Any]],
           let textBlock = content.first,
           let text = textBlock["text"] as? String {
            return text.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        throw NSError(domain: "AIService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid response format"])
    }
}
