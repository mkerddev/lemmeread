import Foundation
import Testing
@testable import Lemmeread_iOS

/// Tests for TranscriptService
@Suite struct TranscriptServiceTests {
    
    @Test("Fetch transcript returns transcript object")
    func testFetchTranscript() async throws {
        let mockClient = MockAPIClient()
        let mockTranscript = Transcript(jobId: "1", text: "Sample transcript", wordCount: 2)
        let endpoint = "\(Constants.transcriptsEndpoint)/1"
        try mockClient.setMockResponse(mockTranscript, for: endpoint)
        
        let transcriptService = TranscriptService(apiClient: mockClient)
        let transcript = try await transcriptService.fetchTranscript(for: "1")
        
        #expect(transcript.jobId == "1")
        #expect(transcript.text == "Sample transcript")
        #expect(transcript.wordCount == 2)
    }
    
    @Test("Fetch summary returns summary object")
    func testFetchSummary() async throws {
        let mockClient = MockAPIClient()
        let mockSummary = Summary(jobId: "1", text: "Sample summary", generatedAt: Date())
        let endpoint = "\(Constants.transcriptsEndpoint)/1/summary"
        try mockClient.setMockResponse(mockSummary, for: endpoint)
        
        let transcriptService = TranscriptService(apiClient: mockClient)
        let summary = try await transcriptService.fetchSummary(for: "1")
        
        #expect(summary.jobId == "1")
        #expect(summary.text == "Sample summary")
    }
    
    @Test("Fetch transcript and summary in parallel")
    func testFetchTranscriptAndSummary() async throws {
        let mockClient = MockAPIClient()
        let mockTranscript = Transcript(jobId: "1", text: "Sample transcript", wordCount: 2)
        let mockSummary = Summary(jobId: "1", text: "Sample summary", generatedAt: Date())
        
        try mockClient.setMockResponse(mockTranscript, for: "\(Constants.transcriptsEndpoint)/1")
        try mockClient.setMockResponse(mockSummary, for: "\(Constants.transcriptsEndpoint)/1/summary")
        
        let transcriptService = TranscriptService(apiClient: mockClient)
        let (transcript, summary) = try await transcriptService.fetchTranscriptAndSummary(for: "1")
        
        #expect(transcript.jobId == "1")
        #expect(summary.jobId == "1")
        #expect(transcript.text == "Sample transcript")
        #expect(summary.text == "Sample summary")
    }
}
