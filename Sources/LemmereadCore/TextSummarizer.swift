import Foundation

public class TextSummarizer {
    private let llmService: LLMService

    public static let defaultSystemPrompt = """
You are a professional summarizer. Your task is to create concise, informative summaries of given text.

Guidelines:
- Compress the text to 25-30% of its original length
- Keep the summary brief and focused on key points
- Use bullet points when summarizing lists or multiple items on the same topic
- Preserve only important details and facts
- Use clear, professional language
- Do not add any information not present in the original text
"""

    public init(llmService: LLMService = LocalLLMService()) {
        self.llmService = llmService
    }

    public func summarize(
        text: String,
        customPrompt: String? = nil
    ) async throws -> String {
        let systemPrompt = customPrompt ?? Self.defaultSystemPrompt
        let summarizationPrompt = "Please summarize the following text:\n\n\(text)"

        let summary = try await llmService.generate(
            prompt: summarizationPrompt,
            systemPrompt: systemPrompt
        )

        return summary
    }
}
