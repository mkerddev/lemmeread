import Foundation

/// Represents a queued or completed summarization job
struct Job: Identifiable, Codable, Equatable {
    let id: String                    // Unique identifier (UUID or server-assigned)
    let url: String                   // YouTube video URL
    let status: JobStatus             // Pending, Processing, Completed, Failed
    let createdAt: Date               // ISO 8601 timestamp
    let completedAt: Date?            // Null until job completes
    let errorMessage: String?         // Null if no error; contains error reason if failed

    enum JobStatus: String, Codable, CaseIterable {
        case pending = "Pending"
        case processing = "Processing"
        case completed = "Completed"
        case failed = "Failed"
    }

    // Computed properties for UI
    var isCompleted: Bool { status == .completed }
    var isFailed: Bool { status == .failed }
    var isProcessing: Bool { status == .processing }
    var isPending: Bool { status == .pending }

    // Job State Machine:
    // Pending → Processing → Completed ✓
    //   ↑                          │
    //   └──────────────────────────┘ (via Retry on failure)
    //
    // Pending → Processing → Failed ✗
    //   ↑                        │
    //   └────────────────────────┘ (via Retry)
}

// MARK: - Mock Extensions for Testing

#if DEBUG
extension Job {
    static func mock(
        id: String = "test-job-1",
        url: String = "https://www.youtube.com/watch?v=test",
        status: Job.JobStatus = .pending,
        createdAt: Date = Date(),
        completedAt: Date? = nil,
        errorMessage: String? = nil
    ) -> Job {
        Job(
            id: id,
            url: url,
            status: status,
            createdAt: createdAt,
            completedAt: completedAt,
            errorMessage: errorMessage
        )
    }

    static let mockPending = Job.mock(status: .pending)
    static let mockProcessing = Job.mock(status: .processing)
    static let mockCompleted = Job.mock(status: .completed, completedAt: Date())
    static let mockFailed = Job.mock(
        status: .failed,
        completedAt: Date(),
        errorMessage: "Transcript not available"
    )
}
#endif
