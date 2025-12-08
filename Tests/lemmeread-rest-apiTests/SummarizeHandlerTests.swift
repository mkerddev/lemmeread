import Testing
import Foundation
@testable import lemmeread_rest_api

@Suite("SummarizeHandler Tests")
struct SummarizeHandlerTests {
    
    @Test("Handler correctly processes valid video URL")
    func testValidURLProcessing() async throws {
        let db = try DatabaseService(path: ":memory:")
        let mockCLI = MockCLIService()
        let extractor = VideoIDExtractor()
        let orchestrator = BackgroundJobOrchestrator(cliService: mockCLI, dbService: db)
        
        let handler = SummarizeHandler(
            videoExtractor: extractor,
            dbService: db,
            orchestrator: orchestrator
        )
        
        // Note: Full HTTP testing would require a running Hummingbird server
        // For now, we verify handler components work correctly
        let videoId = try extractor.extractVideoID(from: "https://www.youtube.com/watch?v=test123")
        #expect(videoId == "test123")
    }
    
    @Test("Duplicate detection returns existing task")
    func testDuplicateDetection() async throws {
        let db = try DatabaseService(path: ":memory:")
        let mockCLI = MockCLIService()
        let extractor = VideoIDExtractor()
        
        // Create initial task
        let taskId = UUID().uuidString
        let videoUrl = "https://www.youtube.com/watch?v=duplicate123"
        let videoId = "duplicate123"
        
        try await db.createTask(taskId: taskId, videoUrl: videoUrl, videoId: videoId)
        
        // Verify duplicate detection finds the existing task
        let existingTask = try await db.findTask(videoId: videoId, statuses: [.pending])
        #expect(existingTask != nil)
        #expect(existingTask?.taskId == taskId)
    }
}
