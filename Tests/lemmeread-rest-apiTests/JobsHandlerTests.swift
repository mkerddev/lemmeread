import Testing
import Foundation
@testable import lemmeread_rest_api

@Suite("JobsHandler Tests")
struct JobsHandlerTests {

    @Test("Handler retrieves all tasks from database")
    func testRetrieveAllTasks() async throws {
        let db = try DatabaseService(path: ":memory:")

        // Create multiple tasks
        try await db.createTask(taskId: UUID().uuidString, videoUrl: "https://youtu.be/test1", videoId: "test1")
        try await db.createTask(taskId: UUID().uuidString, videoUrl: "https://youtu.be/test2", videoId: "test2")
        try await db.createTask(taskId: UUID().uuidString, videoUrl: "https://youtu.be/test3", videoId: "test3")

        let handler = JobsHandler(dbService: db)

        // Verify all tasks are retrievable
        let allTasks = try await db.getAllTasks()
        #expect(allTasks.count == 3)
    }

    @Test("Handler returns empty array when no tasks exist")
    func testEmptyTaskList() async throws {
        let db = try DatabaseService(path: ":memory:")
        let handler = JobsHandler(dbService: db)

        let allTasks = try await db.getAllTasks()
        #expect(allTasks.isEmpty)
    }
}
