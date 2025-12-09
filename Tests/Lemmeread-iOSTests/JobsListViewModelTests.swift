import Foundation
import Testing
@testable import Lemmeread_iOS

/// Tests for JobsListViewModel
@Suite struct JobsListViewModelTests {
    
    @Test("Load jobs populates jobs array")
    @MainActor
    func testLoadJobs() async throws {
        let mockClient = MockAPIClient()
        let mockJobs = [
            Job(id: "1", url: "https://youtube.com/watch?v=abc", status: .pending, createdAt: Date(), completedAt: nil, errorMessage: nil),
            Job(id: "2", url: "https://youtube.com/watch?v=def", status: .completed, createdAt: Date(), completedAt: Date(), errorMessage: nil)
        ]
        try mockClient.setMockResponse(mockJobs, for: Constants.jobsEndpoint)
        
        let jobService = JobService(apiClient: mockClient)
        let viewModel = JobsListViewModel(jobService: jobService)
        
        await viewModel.loadJobs()
        
        #expect(viewModel.jobs.count == 2)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.errorMessage == nil)
    }
    
    @Test("Load jobs sets error message on failure")
    @MainActor
    func testLoadJobsError() async throws {
        let mockClient = MockAPIClient()
        mockClient.shouldFail = true
        
        let jobService = JobService(apiClient: mockClient)
        let viewModel = JobsListViewModel(jobService: jobService)
        
        await viewModel.loadJobs()
        
        #expect(viewModel.jobs.isEmpty)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.errorMessage != nil)
    }
    
    @Test("Delete job removes job from list")
    @MainActor
    func testDeleteJob() async throws {
        let mockClient = MockAPIClient()
        let mockJobs = [
            Job(id: "1", url: "https://youtube.com/watch?v=abc", status: .pending, createdAt: Date(), completedAt: nil, errorMessage: nil)
        ]
        try mockClient.setMockResponse(mockJobs, for: Constants.jobsEndpoint)
        try mockClient.setMockResponse(EmptyResponse(), for: "\(Constants.jobsEndpoint)/1")
        
        let jobService = JobService(apiClient: mockClient)
        let viewModel = JobsListViewModel(jobService: jobService)
        
        await viewModel.loadJobs()
        #expect(viewModel.jobs.count == 1)
        
        await viewModel.deleteJob("1")
        #expect(viewModel.jobs.isEmpty)
    }
    
    @Test("Sort jobs by newest")
    @MainActor
    func testSortJobsByNewest() async throws {
        let mockClient = MockAPIClient()
        let date1 = Date()
        let date2 = date1.addingTimeInterval(-3600) // 1 hour earlier
        let mockJobs = [
            Job(id: "1", url: "https://youtube.com/watch?v=abc", status: .pending, createdAt: date2, completedAt: nil, errorMessage: nil),
            Job(id: "2", url: "https://youtube.com/watch?v=def", status: .completed, createdAt: date1, completedAt: nil, errorMessage: nil)
        ]
        try mockClient.setMockResponse(mockJobs, for: Constants.jobsEndpoint)
        
        let jobService = JobService(apiClient: mockClient)
        let viewModel = JobsListViewModel(jobService: jobService)
        
        await viewModel.loadJobs()
        viewModel.sortJobs(by: .newest)
        
        let sorted = viewModel.sortedJobs
        #expect(sorted[0].id == "2") // Newest first
        #expect(sorted[1].id == "1")
    }
    
    @Test("Sort jobs by oldest")
    @MainActor
    func testSortJobsByOldest() async throws {
        let mockClient = MockAPIClient()
        let date1 = Date()
        let date2 = date1.addingTimeInterval(-3600)
        let mockJobs = [
            Job(id: "1", url: "https://youtube.com/watch?v=abc", status: .pending, createdAt: date2, completedAt: nil, errorMessage: nil),
            Job(id: "2", url: "https://youtube.com/watch?v=def", status: .completed, createdAt: date1, completedAt: nil, errorMessage: nil)
        ]
        try mockClient.setMockResponse(mockJobs, for: Constants.jobsEndpoint)
        
        let jobService = JobService(apiClient: mockClient)
        let viewModel = JobsListViewModel(jobService: jobService)
        
        await viewModel.loadJobs()
        viewModel.sortJobs(by: .oldest)
        
        let sorted = viewModel.sortedJobs
        #expect(sorted[0].id == "1") // Oldest first
        #expect(sorted[1].id == "2")
    }
    
    @Test("Sort jobs by status")
    @MainActor
    func testSortJobsByStatus() async throws {
        let mockClient = MockAPIClient()
        let mockJobs = [
            Job(id: "1", url: "https://youtube.com/watch?v=abc", status: .completed, createdAt: Date(), completedAt: Date(), errorMessage: nil),
            Job(id: "2", url: "https://youtube.com/watch?v=def", status: .processing, createdAt: Date(), completedAt: nil, errorMessage: nil),
            Job(id: "3", url: "https://youtube.com/watch?v=ghi", status: .pending, createdAt: Date(), completedAt: nil, errorMessage: nil)
        ]
        try mockClient.setMockResponse(mockJobs, for: Constants.jobsEndpoint)
        
        let jobService = JobService(apiClient: mockClient)
        let viewModel = JobsListViewModel(jobService: jobService)
        
        await viewModel.loadJobs()
        viewModel.sortJobs(by: .byStatus)
        
        let sorted = viewModel.sortedJobs
        #expect(sorted[0].status == .processing) // Processing first
        #expect(sorted[1].status == .pending)
        #expect(sorted[2].status == .completed)
    }
    
    @Test("Refresh jobs reloads data")
    @MainActor
    func testRefreshJobs() async throws {
        let mockClient = MockAPIClient()
        let mockJobs = [
            Job(id: "1", url: "https://youtube.com/watch?v=abc", status: .pending, createdAt: Date(), completedAt: nil, errorMessage: nil)
        ]
        try mockClient.setMockResponse(mockJobs, for: Constants.jobsEndpoint)
        
        let jobService = JobService(apiClient: mockClient)
        let viewModel = JobsListViewModel(jobService: jobService)
        
        await viewModel.refreshJobs()
        
        #expect(viewModel.jobs.count == 1)
        #expect(viewModel.isLoading == false)
    }
}
