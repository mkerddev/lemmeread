import Foundation

/// Represents the AI-generated summary of a transcript
struct Summary: Codable, Equatable {
    let jobId: String           // Reference to Job.id
    let text: String            // AI-generated summary
    let generatedAt: Date       // ISO 8601 timestamp when summary was created
}

// MARK: - Mock Extensions for Testing

#if DEBUG
extension Summary {
    static func mock(
        jobId: String = "test-job-1",
        text: String = "This is a concise summary of the transcript content.",
        generatedAt: Date = Date()
    ) -> Summary {
        Summary(jobId: jobId, text: text, generatedAt: generatedAt)
    }

    static let mockSample = Summary.mock()
}
#endif
