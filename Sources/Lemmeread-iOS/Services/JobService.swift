import Foundation

/// Service for managing jobs via REST API
actor JobService {
    private let apiClient: any APIClient
    
    init(apiClient: any APIClient) {
        self.apiClient = apiClient
    }
    
    /// Fetch all jobs from API
    /// - Returns: Array of Job objects
    func fetchAllJobs() async throws -> [Job] {
        return try await apiClient.get(Constants.jobsEndpoint)
    }
    
    /// Fetch a single job by ID
    /// - Parameter id: Job identifier
    /// - Returns: Job object
    func fetchJob(by id: String) async throws -> Job {
        let endpoint = "\(Constants.jobsEndpoint)/\(id)"
        return try await apiClient.get(endpoint)
    }
    
    /// Delete a job by ID
    /// - Parameter id: Job identifier
    func deleteJob(by id: String) async throws {
        let endpoint = "\(Constants.jobsEndpoint)/\(id)"
        try await apiClient.delete(endpoint)
    }
    
    /// Submit a new job with YouTube URL
    /// - Parameter url: YouTube video URL
    /// - Returns: Newly created Job object
    func submitJob(url: URL) async throws -> Job {
        struct SummarizeRequest: Encodable {
            let url: String
        }
        
        let request = SummarizeRequest(url: url.absoluteString)
        return try await apiClient.post(Constants.summarizeEndpoint, body: request)
    }
    
    /// Poll job status (fetch single job repeatedly until completed or failed)
    /// - Parameters:
    ///   - jobID: Job identifier
    ///   - interval: Polling interval in seconds (default: 5.0)
    ///   - maxAttempts: Maximum polling attempts (default: 60, which is 5 minutes at 5s intervals)
    /// - Returns: Final Job object when completed or failed
    func pollJobStatus(jobID: String, interval: TimeInterval = 5.0, maxAttempts: Int = 60) async throws -> Job {
        var attempts = 0
        
        while attempts < maxAttempts {
            let job = try await fetchJob(by: jobID)
            
            if job.status == .completed || job.status == .failed {
                return job
            }
            
            attempts += 1
            try await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
        }
        
        throw APIError.unknown("Job polling timed out after \(maxAttempts) attempts")
    }
}
