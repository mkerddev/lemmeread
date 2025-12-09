import Foundation

/// Central configuration for API endpoints and constants
struct Constants {
    // MARK: - API Configuration

    /// Base URL for the REST API
    /// Development: http://localhost:8080
    /// Production: https://api.lemmeread.dev
    static let apiBaseURL: String = {
        #if DEBUG
        return "http://localhost:8080"
        #else
        return "https://api.lemmeread.dev"
        #endif
    }()

    // MARK: - API Endpoints

    static let summarizeEndpoint = "/api/v1/summarize"
    static let jobsEndpoint = "/api/v1/jobs"
    static let transcriptsEndpoint = "/api/v1/transcripts"

    // MARK: - Polling Configuration

    /// Default polling interval in seconds (min: 3, max: 10)
    static let defaultPollingInterval: TimeInterval = 5.0
    static let minPollingInterval: TimeInterval = 3.0
    static let maxPollingInterval: TimeInterval = 10.0

    // MARK: - User Defaults Keys

    static let pollingIntervalKey = "com.lemmeread.pollingInterval"

    // MARK: - UI Configuration

    /// Maximum number of concurrent API requests
    static let maxConcurrentRequests = 3

    /// Request timeout in seconds
    static let requestTimeout: TimeInterval = 60.0

    // MARK: - Network Detection

    /// Minimum time between network status checks (in seconds)
    static let networkCheckInterval: TimeInterval = 1.0

    // MARK: - Error Messages

    static let networkErrorMessage = "Check your connection"
    static let serverErrorMessage = "Server error, try again later"
    static let invalidURLErrorMessage = "URL is not a valid YouTube link"
}
