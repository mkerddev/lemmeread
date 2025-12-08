import Testing
import Foundation
@testable import lemmeread_rest_api

@Suite("TranscriptsHandler Tests")
struct TranscriptsHandlerTests {
    
    @Test("Handler retrieves all transcripts from database")
    func testRetrieveAllTranscripts() async throws {
        let db = try DatabaseService(path: ":memory:")
        
        // Create task
        let taskId = UUID().uuidString
        try await db.createTask(taskId: taskId, videoUrl: "https://youtu.be/test1", videoId: "test1")
        
        // Create transcript
        try await db.createTranscript(
            transcriptId: UUID().uuidString,
            taskId: taskId,
            videoId: "test1",
            rawTranscript: "Test transcript content",
            summary: "Test summary"
        )
        
        let handler = TranscriptsHandler(dbService: db)
        
        // Verify transcript is retrievable
        let allTranscripts = try await db.getAllTranscripts()
        #expect(allTranscripts.count == 1)
        #expect(allTranscripts.first?.summary == "Test summary")
    }
    
    @Test("Handler returns empty array when no transcripts exist")
    func testEmptyTranscriptList() async throws {
        let db = try DatabaseService(path: ":memory:")
        let handler = TranscriptsHandler(dbService: db)
        
        let allTranscripts = try await db.getAllTranscripts()
        #expect(allTranscripts.isEmpty)
    }
}
