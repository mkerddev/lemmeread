import Foundation
import Testing

@testable import Lemmeread_iOS

@Suite("APIClient Tests")
struct APIClientTests {
    var mockClient: MockAPIClient!

    init() {
        mockClient = MockAPIClient()
    }

    // MARK: - Job Endpoint Tests

    @Test("GET /jobs returns array of jobs")
    func getJobsReturnsArray() async throws {
        // Arrange
        let mockJobs = [
            Job.mock(id: "1", status: .pending),
            Job.mock(id: "2", status: .processing),
            Job.mock(id: "3", status: .completed)
        ]
        try mockClient.setMockResponse(mockJobs, for: Constants.jobsEndpoint)

        // Act
        let jobs: [Job] = try await mockClient.get(Constants.jobsEndpoint)

        // Assert
        #expect(jobs.count == 3)
        #expect(jobs[0].id == "1")
        #expect(jobs[0].status == .pending)
    }

    @Test("POST /summarize creates new job")
    func postSummarizeCreatesJob() async throws {
        // Arrange
        let mockJob = Job.mock(status: .pending)
        let endpoint = Constants.summarizeEndpoint
        try mockClient.setMockResponse(mockJob, for: endpoint)

        let body = ["url": "https://www.youtube.com/watch?v=test"]
        let bodyData = try JSONEncoder().encode(body)
        let bodyString = String(data: bodyData, encoding: .utf8)!

        // Act
        let result: Job = try await mockClient.postJSON(endpoint, body: bodyString)

        // Assert
        #expect(result.status == .pending)
        #expect(mockClient.wasCalled(endpoint))
    }

    @Test("DELETE /jobs/{id} removes job")
    func deleteJobRemovesJob() async throws {
        // Arrange
        let jobId = "test-job-1"
        let endpoint = Constants.jobsEndpoint + "/\(jobId)"

        // Act
        try await mockClient.delete(endpoint)

        // Assert
        #expect(mockClient.wasCalled(endpoint))
    }

    // MARK: - Transcript Endpoint Tests

    @Test("GET /transcripts/{id} returns transcript")
    func getTranscriptReturnsTranscript() async throws {
        // Arrange
        let mockTranscript = Transcript.mock()
        let endpoint = Constants.transcriptsEndpoint + "/test-job-1"
        try mockClient.setMockResponse(mockTranscript, for: endpoint)

        // Act
        let transcript: Transcript = try await mockClient.get(endpoint)

        // Assert
        #expect(transcript.jobId == "test-job-1")
        #expect(transcript.wordCount == 14)
    }

    // MARK: - Error Handling Tests

    @Test("Network error thrown for no internet")
    func networkErrorThrown() async throws {
        // Arrange
        mockClient.setMockError(APIError.networkFailure("No internet"))

        // Act & Assert
        await #expect(throws: APIError.self) {
            let _: [Job] = try await mockClient.get(Constants.jobsEndpoint)
        }
    }

    @Test("Server error thrown for 5xx response")
    func serverErrorThrown() async throws {
        // Arrange
        mockClient.setMockError(APIError.serverError(500, "Internal Server Error"))

        // Act & Assert
        await #expect(throws: APIError.self) {
            let _: [Job] = try await mockClient.get(Constants.jobsEndpoint)
        }
    }

    @Test("Invalid URL error thrown for bad URL")
    func invalidURLErrorThrown() async throws {
        // Arrange
        mockClient.setMockError(APIError.invalidURL)

        // Act & Assert
        await #expect(throws: APIError.self) {
            let _: Job = try await mockClient.post(
                Constants.summarizeEndpoint,
                body: ["url": "http://example.com"]
            )
        }
    }

    // MARK: - Request Tracking Tests

    @Test("Request tracking counts calls")
    func requestTrackingCountsCalls() async throws {
        // Arrange
        let mockJobs = [Job.mock()]
        try mockClient.setMockResponse(mockJobs, for: Constants.jobsEndpoint)

        // Act
        _ = try await mockClient.get(Constants.jobsEndpoint) as [Job]
        _ = try await mockClient.get(Constants.jobsEndpoint) as [Job]

        // Assert
        #expect(mockClient.callCount(Constants.jobsEndpoint) == 2)
    }

    @Test("Multiple endpoints tracked independently")
    func multipleEndpointsTracked() async throws {
        // Arrange
        let mockJobs = [Job.mock()]
        let mockTranscript = Transcript.mock()
        try mockClient.setMockResponse(mockJobs, for: Constants.jobsEndpoint)
        try mockClient.setMockResponse(
            mockTranscript,
            for: Constants.transcriptsEndpoint + "/1"
        )

        // Act
        _ = try await mockClient.get(Constants.jobsEndpoint) as [Job]
        _ = try await mockClient.get(Constants.transcriptsEndpoint + "/1") as Transcript
        _ = try await mockClient.get(Constants.jobsEndpoint) as [Job]

        // Assert
        #expect(mockClient.callCount(Constants.jobsEndpoint) == 2)
        #expect(mockClient.callCount(Constants.transcriptsEndpoint + "/1") == 1)
    }
}
