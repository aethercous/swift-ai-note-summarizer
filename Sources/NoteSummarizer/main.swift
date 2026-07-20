import Foundation

struct Config {
    static var apiKey: String {
        ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? ""
    }
    static var model: String {
        ProcessInfo.processInfo.environment["OPENAI_MODEL"] ?? "gpt-4o-mini"
    }
}

struct ChatMessage: Codable {
    let role: String
    let content: String
}

struct ChatRequest: Codable {
    let model: String
    let messages: [ChatMessage]
    let temperature: Double
}

struct ChatChoice: Codable {
    struct Message: Codable { let content: String? }
    let message: Message
}

struct ChatResponse: Codable {
    let choices: [ChatChoice]
}

func loadDotEnv() {
    let url = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(".env")
    guard let raw = try? String(contentsOf: url, encoding: .utf8) else { return }
    for line in raw.split(separator: "\n") {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
        let parts = trimmed.split(separator: "=", maxSplits: 1)
        guard parts.count == 2 else { continue }
        setenv(String(parts[0]), String(parts[1]), 1)
    }
}

func summarize(text: String) async throws -> String {
    guard !Config.apiKey.isEmpty else {
        throw NSError(domain: "NoteSummarizer", code: 1, userInfo: [
            NSLocalizedDescriptionKey: "OPENAI_API_KEY missing. See DIRECTIONS.md"
        ])
    }
    let body = ChatRequest(
        model: Config.model,
        messages: [
            ChatMessage(role: "system", content: "You are a concise note summarizer. Return bullet points then a 2-sentence summary."),
            ChatMessage(role: "user", content: text)
        ],
        temperature: 0.2
    )
    var request = URLRequest(url: URL(string: "https://api.openai.com/v1/chat/completions")!)
    request.httpMethod = "POST"
    request.setValue("Bearer \(Config.apiKey)", forHTTPHeaderField: "Authorization")
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try JSONEncoder().encode(body)

    let (data, response) = try await URLSession.shared.data(for: request)
    guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
        let msg = String(data: data, encoding: .utf8) ?? "request failed"
        throw NSError(domain: "NoteSummarizer", code: 2, userInfo: [NSLocalizedDescriptionKey: msg])
    }
    let decoded = try JSONDecoder().decode(ChatResponse.self, from: data)
    return decoded.choices.first?.message.content ?? ""
}

@main
struct NoteSummarizerApp {
    static func main() async {
        loadDotEnv()
        let args = Array(CommandLine.arguments.dropFirst())
        guard let path = args.first else {
            fputs("Usage: swift run NoteSummarizer <file.txt>\n", stderr)
            exit(1)
        }
        do {
            let text = try String(contentsOfFile: path, encoding: .utf8)
            let out = try await summarize(text: text)
            print(out)
        } catch {
            fputs("Error: \(error.localizedDescription)\n", stderr)
            exit(1)
        }
    }
}
