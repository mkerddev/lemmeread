import Foundation

/// Represents a queued task for video summarization
struct QueuedTask: Codable, Sendable {
    let taskId: String
    let videoId: String
    let videoUrl: String
    let status: TaskStatus
    let errorReason: String?
    let createdAt: Date
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case taskId = "task_id"
        case videoId = "video_id"
        case videoUrl = "video_url"
        case status
        case errorReason = "error_reason"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

/// Task status enum
enum TaskStatus: String, Codable, Sendable {
    case pending
    case downloading
    case summarizing
    case completed
    case failed
}
