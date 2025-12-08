import Testing
import Foundation
@testable import lemmeread_rest_api

@Suite("DatabaseService Tests")
struct DatabaseServiceTests {

    @Test("Create and retrieve task")
    func testCreateAndRetrieveTask() async throws {
        // Use in-memory database for testing
        let db = try DatabaseService(path: ":memory:")

        let taskId = UUID().uuidString
        let videoUrl = "https://www.youtube.com/watch?v=test123"
        let videoId = "test123"

        try await db.createTask(taskId: taskId, videoUrl: videoUrl, videoId: videoId)

        let tasks = try await db.getAllTasks()
        #expect(tasks.count == 1)
        #expect(tasks.first?.taskId == taskId)
        #expect(tasks.first?.videoId == videoId)
        #expect(tasks.first?.status == .pending)
    }

    @Test("Find task by video ID and status")
    func testFindTaskByVideoIDAndStatus() async throws {
        let db = try DatabaseService(path: ":memory:")

        let taskId = UUID().uuidString
        let videoUrl = "https://www.youtube.com/watch?v=test456"
        let videoId = "test456"

        try await db.createTask(taskId: taskId, videoUrl: videoUrl, videoId: videoId)

        let foundTask = try await db.findTask(videoId: videoId, statuses: [.pending])
        #expect(foundTask != nil)
        #expect(foundTask?.taskId == taskId)

        let notFoundTask = try await db.findTask(videoId: videoId, statuses: [.completed])
        #expect(notFoundTask == nil)
    }

    @Test("Update task status")
    func testUpdateTaskStatus() async throws {
        let db = try DatabaseService(path: ":memory:")

        let taskId = UUID().uuidString
        let videoUrl = "https://www.youtube.com/watch?v=test789"
        let videoId = "test789"

        try await db.createTask(taskId: taskId, videoUrl: videoUrl, videoId: videoId)

        try await db.updateTaskStatus(taskId: taskId, status: .downloading)

        let tasks = try await db.getAllTasks()
        #expect(tasks.first?.status == .downloading)
    }

    @Test("Create and retrieve transcript")
    func testCreateAndRetrieveTranscript() async throws {
        let db = try DatabaseService(path: ":memory:")

        let taskId = UUID().uuidString
        let videoUrl = "https://www.youtube.com/watch?v=test999"
        let videoId = "test999"

        try await db.createTask(taskId: taskId, videoUrl: videoUrl, videoId: videoId)

        let transcriptId = UUID().uuidString
        let rawTranscript = "This is a test transcript."
        let summary = "Test summary."

        try await db.createTranscript(
            transcriptId: transcriptId,
            taskId: taskId,
            videoId: videoId,
            rawTranscript: rawTranscript,
            summary: summary
        )

        let transcripts = try await db.getAllTranscripts()
        #expect(transcripts.count == 1)
        #expect(transcripts.first?.transcriptId == transcriptId)
        #expect(transcripts.first?.taskId == taskId)
        #expect(transcripts.first?.rawTranscript == rawTranscript)
        #expect(transcripts.first?.summary == summary)
    }

    @Test("Get transcript by task ID")
    func testGetTranscriptByTaskID() async throws {
        let db = try DatabaseService(path: ":memory:")

        let taskId = UUID().uuidString
        let videoUrl = "https://www.youtube.com/watch?v=test111"
        let videoId = "test111"

        try await db.createTask(taskId: taskId, videoUrl: videoUrl, videoId: videoId)

        let transcriptId = UUID().uuidString
        try await db.createTranscript(
            transcriptId: transcriptId,
            taskId: taskId,
            videoId: videoId,
            rawTranscript: "Transcript content",
            summary: "Summary content"
        )

        let transcript = try await db.getTranscript(taskId: taskId)
        #expect(transcript != nil)
        #expect(transcript?.transcriptId == transcriptId)
    }
}
