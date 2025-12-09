import Foundation

/// Represents the original video transcript
struct Transcript: Codable, Equatable {
    let jobId: String           // Reference to Job.id
    let text: String            // Original video transcript
    let wordCount: Int          // Number of words in transcript
}

// MARK: - Mock Extensions for Testing

#if DEBUG
extension Transcript {
    static func mock(
        jobId: String = "test-job-1",
        text: String = "This is a sample transcript. It contains multiple sentences and words for testing purposes.",
        wordCount: Int = 14
    ) -> Transcript {
        Transcript(jobId: jobId, text: text, wordCount: wordCount)
    }

    static let mockSample = Transcript.mock()
}
#endif
