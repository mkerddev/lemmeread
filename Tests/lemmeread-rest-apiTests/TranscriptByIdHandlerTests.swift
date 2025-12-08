import Testing
import Foundation
@testable import lemmeread_rest_api

/// Tests for TranscriptByIdHandler - GET /api/v1/transcripts/:id and DELETE /api/v1/transcripts/:id
struct TranscriptByIdHandlerTests {
    @Test("Get transcript by ID returns transcript when found")
    func testGetTranscriptByIdSuccess() async throws {
        // Create in-memory database
        let dbService = try DatabaseService(path: ":memory:")

        // Insert a test task first
        try await dbService.createTask(
            taskId: "task-789",
            videoUrl: "https://www.youtube.com/watch?v=ghi789",
            videoId: "ghi789"
        )

        // Insert a test transcript
        try await dbService.createTranscript(
            transcriptId: "transcript-123",
            taskId: "task-789",
            videoId: "ghi789",
            rawTranscript: "This is a test transcript.",
            summary: "Test summary."
        )

        // Retrieve and verify
        let transcript = try await dbService.getTranscriptById(transcriptId: "transcript-123")
        #expect(transcript != nil)
        #expect(transcript?.transcriptId == "transcript-123")
        #expect(transcript?.videoId == "ghi789")
        #expect(transcript?.rawTranscript == "This is a test transcript.")
        #expect(transcript?.summary == "Test summary.")
    }

    @Test("Get transcript by ID returns nil when not found")
    func testGetTranscriptByIdNotFound() async throws {
        // Create in-memory database
        let dbService = try DatabaseService(path: ":memory:")

        // Try to retrieve non-existent transcript
        let transcript = try await dbService.getTranscriptById(transcriptId: "nonexistent")
        #expect(transcript == nil)
    }

    @Test("Delete transcript removes transcript when found")
    func testDeleteTranscriptSuccess() async throws {
        // Create in-memory database
        let dbService = try DatabaseService(path: ":memory:")

        // Insert a test task
        try await dbService.createTask(
            taskId: "task-101",
            videoUrl: "https://www.youtube.com/watch?v=jkl101",
            videoId: "jkl101"
        )

        // Insert a test transcript
        try await dbService.createTranscript(
            transcriptId: "transcript-456",
            taskId: "task-101",
            videoId: "jkl101",
            rawTranscript: "Another test transcript.",
            summary: "Another summary."
        )

        // Verify transcript exists
        let transcriptBefore = try await dbService.getTranscriptById(transcriptId: "transcript-456")
        #expect(transcriptBefore != nil)

        // Delete transcript
        let deleted = try await dbService.deleteTranscript(transcriptId: "transcript-456")
        #expect(deleted == true)

        // Verify transcript no longer exists
        let transcriptAfter = try await dbService.getTranscriptById(transcriptId: "transcript-456")
        #expect(transcriptAfter == nil)
    }

    @Test("Delete transcript returns false when not found")
    func testDeleteTranscriptNotFound() async throws {
        // Create in-memory database
        let dbService = try DatabaseService(path: ":memory:")

        // Try to delete non-existent transcript
        let deleted = try await dbService.deleteTranscript(transcriptId: "nonexistent")
        #expect(deleted == false)
    }
}
