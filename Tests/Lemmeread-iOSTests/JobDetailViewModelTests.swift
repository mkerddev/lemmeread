import Foundation
import Testing
@testable import Lemmeread_iOS

/// Tests for JobDetailViewModel
@Suite struct JobDetailViewModelTests {
    
    @Test("Job detail ViewModel initializes with job")
    func testInitialization() async throws {
        let mockClient = MockAPIClient()
        let job = Job(id: "1", url: "https://youtube.com/watch?v=abc", status: .pending, createdAt: Date(), completedAt: nil, errorMessage: nil)
        let jobService = JobService(apiClient: mockClient)
        let transcriptService = TranscriptService(apiClient: mockClient)
        
        let viewModel = await JobDetailViewModel(job: job, jobService: jobService, transcriptService: transcriptService)
        
        let vmJob = await viewModel.job
        #expect(vmJob.id == "1")
        #expect(vmJob.status == .pending)
    }
}
