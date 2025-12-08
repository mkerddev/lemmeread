import Testing
import Foundation
@testable import lemmeread_rest_api

/// Tests for JobByIdHandler - GET /api/v1/jobs/:id
struct JobByIdHandlerTests {
    @Test("Get job by ID returns task when found")
    func testGetJobByIdSuccess() async throws {
        // Create in-memory database
        let dbService = try DatabaseService(path: ":memory:")

        // Insert a test task
        try await dbService.createTask(
            taskId: "task-123",
            videoUrl: "https://www.youtube.com/watch?v=abc123",
            videoId: "abc123"
        )

        // Retrieve and verify
        let task = try await dbService.getTaskById(taskId: "task-123")
        #expect(task != nil)
        #expect(task?.taskId == "task-123")
        #expect(task?.videoId == "abc123")
        #expect(task?.status == .pending)
    }

    @Test("Get job by ID returns nil when not found")
    func testGetJobByIdNotFound() async throws {
        // Create in-memory database
        let dbService = try DatabaseService(path: ":memory:")

        // Try to retrieve non-existent task
        let task = try await dbService.getTaskById(taskId: "nonexistent")
        #expect(task == nil)
    }

    @Test("Delete job removes task when found")
    func testDeleteJobSuccess() async throws {
        // Create in-memory database
        let dbService = try DatabaseService(path: ":memory:")

        // Insert a test task
        try await dbService.createTask(
            taskId: "task-456",
            videoUrl: "https://www.youtube.com/watch?v=def456",
            videoId: "def456"
        )

        // Verify task exists
        let taskBefore = try await dbService.getTaskById(taskId: "task-456")
        #expect(taskBefore != nil)

        // Delete task
        let deleted = try await dbService.deleteTask(taskId: "task-456")
        #expect(deleted == true)

        // Verify task no longer exists
        let taskAfter = try await dbService.getTaskById(taskId: "task-456")
        #expect(taskAfter == nil)
    }

    @Test("Delete job returns false when not found")
    func testDeleteJobNotFound() async throws {
        // Create in-memory database
        let dbService = try DatabaseService(path: ":memory:")

        // Try to delete non-existent task
        let deleted = try await dbService.deleteTask(taskId: "nonexistent")
        #expect(deleted == false)
    }
}
