import Foundation

/// Represents a completed transcript with summary
struct Transcript: Codable, Sendable {
    let transcriptId: String
    let taskId: String
    let videoId: String
    let rawTranscript: String
    let summary: String
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case transcriptId = "transcript_id"
        case taskId = "task_id"
        case videoId = "video_id"
        case rawTranscript = "raw_transcript"
        case summary
        case createdAt = "created_at"
    }
}
