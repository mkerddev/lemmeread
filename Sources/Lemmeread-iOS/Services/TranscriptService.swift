import Foundation

/// Service for fetching transcripts and summaries via REST API
actor TranscriptService {
    private let apiClient: any APIClient
    
    init(apiClient: any APIClient) {
        self.apiClient = apiClient
    }
    
    /// Fetch transcript for a job
    /// - Parameter jobID: Job identifier
    /// - Returns: Transcript object
    func fetchTranscript(for jobID: String) async throws -> Transcript {
        let endpoint = "\(Constants.transcriptsEndpoint)/\(jobID)"
        return try await apiClient.get(endpoint)
    }
    
    /// Fetch summary for a job  
    /// - Parameter jobID: Job identifier
    /// - Returns: Summary object
    func fetchSummary(for jobID: String) async throws -> Summary {
        let endpoint = "\(Constants.transcriptsEndpoint)/\(jobID)/summary"
        return try await apiClient.get(endpoint)
    }
    
    /// Fetch both transcript and summary in parallel
    /// - Parameter jobID: Job identifier
    /// - Returns: Tuple of (Transcript, Summary)
    func fetchTranscriptAndSummary(for jobID: String) async throws -> (Transcript, Summary) {
        async let transcript = fetchTranscript(for: jobID)
        async let summary = fetchSummary(for: jobID)
        
        return try await (transcript, summary)
    }
}
