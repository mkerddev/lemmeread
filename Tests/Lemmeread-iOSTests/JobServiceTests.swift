import Foundation
import Testing
@testable import Lemmeread_iOS

/// Tests for JobService
@Suite struct JobServiceTests {
    
    @Test("Fetch all jobs returns array of jobs")
    func testFetchAllJobs() async throws {
        let mockClient = MockAPIClient()
        let mockJobs = [
            Job(id: "1", url: "https://youtube.com/watch?v=abc", status: .pending, createdAt: Date(), completedAt: nil, errorMessage: nil),
            Job(id: "2", url: "https://youtube.com/watch?v=def", status: .completed, createdAt: Date(), completedAt: Date(), errorMessage: nil)
        ]
        try mockClient.setMockResponse(mockJobs, for: Constants.jobsEndpoint)
        
        let jobService = JobService(apiClient: mockClient)
        let jobs = try await jobService.fetchAllJobs()
        
        #expect(jobs.count == 2)
        #expect(jobs[0].id == "1")
        #expect(jobs[1].id == "2")
    }
    
    @Test("Fetch single job by ID returns job")
    func testFetchJobByID() async throws {
        let mockClient = MockAPIClient()
        let mockJob = Job(id: "1", url: "https://youtube.com/watch?v=abc", status: .processing, createdAt: Date(), completedAt: nil, errorMessage: nil)
        let endpoint = "\(Constants.jobsEndpoint)/1"
        try mockClient.setMockResponse(mockJob, for: endpoint)
        
        let jobService = JobService(apiClient: mockClient)
        let job = try await jobService.fetchJob(by: "1")
        
        #expect(job.id == "1")
        #expect(job.status == .processing)
    }
    
    @Test("Delete job by ID calls correct endpoint")
    func testDeleteJob() async throws {
        let mockClient = MockAPIClient()
        let endpoint = "\(Constants.jobsEndpoint)/1"
        try mockClient.setMockResponse(EmptyResponse(), for: endpoint)
        
        let jobService = JobService(apiClient: mockClient)
        try await jobService.deleteJob(by: "1")
        
        #expect(mockClient.deleteCalled == true)
    }
    
    @Test("Submit job returns new job")
    func testSubmitJob() async throws {
        let mockClient = MockAPIClient()
        let mockJob = Job(id: "new-job", url: "https://youtube.com/watch?v=xyz", status: .pending, createdAt: Date(), completedAt: nil, errorMessage: nil)
        try mockClient.setMockResponse(mockJob, for: Constants.summarizeEndpoint)
        
        let jobService = JobService(apiClient: mockClient)
        let url = URL(string: "https://youtube.com/watch?v=xyz")!
        let job = try await jobService.submitJob(url: url)
        
        #expect(job.id == "new-job")
        #expect(job.status == .pending)
    }
    
    @Test("Poll job status returns completed job")
    func testPollJobStatus() async throws {
        let mockClient = MockAPIClient()
        let completedJob = Job(id: "1", url: "https://youtube.com/watch?v=abc", status: .completed, createdAt: Date(), completedAt: Date(), errorMessage: nil)
        let endpoint = "\(Constants.jobsEndpoint)/1"
        try mockClient.setMockResponse(completedJob, for: endpoint)
        
        let jobService = JobService(apiClient: mockClient)
        let job = try await jobService.pollJobStatus(jobID: "1", interval: 0.1, maxAttempts: 5)
        
        #expect(job.status == .completed)
    }
    
    @Test("Poll job status returns failed job")
    func testPollJobStatusFailed() async throws {
        let mockClient = MockAPIClient()
        let failedJob = Job(id: "1", url: "https://youtube.com/watch?v=abc", status: .failed, createdAt: Date(), completedAt: nil, errorMessage: "Processing failed")
        let endpoint = "\(Constants.jobsEndpoint)/1"
        try mockClient.setMockResponse(failedJob, for: endpoint)
        
        let jobService = JobService(apiClient: mockClient)
        let job = try await jobService.pollJobStatus(jobID: "1", interval: 0.1, maxAttempts: 5)
        
        #expect(job.status == .failed)
        #expect(job.errorMessage == "Processing failed")
    }
}
