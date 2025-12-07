import Foundation

public struct CoreLogic {
    private let llmService: LLMService
    private let summarizer: TextSummarizer

    public init(llmService: LLMService = LocalLLMService()) {
        self.llmService = llmService
        self.summarizer = TextSummarizer(llmService: llmService)
    }

    public func summarizeFile(
        at filePath: String,
        customPrompt: String? = nil
    ) async throws -> String {
        // Validate file type
        _ = try FileHandler.getFileType(for: filePath)

        // Read file content (throws emptyFile error if file is empty)
        let content = try FileHandler.readFile(at: filePath)

        // Perform summarization
        let summary = try await summarizer.summarize(
            text: content,
            customPrompt: customPrompt
        )

        return summary
    }

    @discardableResult
    public func run() async throws -> String {
        print("Lemmeread CLI running...")
        let response = try await llmService.generate(
            prompt: "Hello, world!",
            systemPrompt: "You are a helpful assistant."
        )
        print("LLM Response: \(response)")
        return response
    }
}
