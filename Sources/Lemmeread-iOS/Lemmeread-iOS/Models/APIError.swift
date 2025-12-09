import Foundation

/// Represents errors that can occur during API communication
enum APIError: Error, LocalizedError, Equatable {
    case networkFailure(String)        // Network timeout, no internet
    case serverError(Int, String)      // 5xx responses
    case invalidURL                    // Non-YouTube URL or invalid format
    case jsonParseError(String)        // Decoding failure
    case unknown(String)               // Generic error

    var errorDescription: String? {
        switch self {
        case .networkFailure(let msg):
            return "Network Error: \(msg). Check your connection."
        case .serverError(let code, let msg):
            return "Server Error (\(code)): \(msg). Try again later."
        case .invalidURL:
            return "URL is not a valid YouTube link. Please share a valid YouTube video."
        case .jsonParseError(let msg):
            return "Failed to parse response: \(msg)"
        case .unknown(let msg):
            return "Unknown error: \(msg)"
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .networkFailure:
            return "Check your internet connection and try again."
        case .serverError:
            return "The server is experiencing issues. Please try again later."
        case .invalidURL:
            return "Only YouTube video URLs are supported."
        case .jsonParseError:
            return "The response format was unexpected. Please try again."
        case .unknown:
            return "An unexpected error occurred. Please try again."
        }
    }

    // MARK: - Equatable

    static func == (lhs: APIError, rhs: APIError) -> Bool {
        switch (lhs, rhs) {
        case let (.networkFailure(lhs), .networkFailure(rhs)):
            return lhs == rhs
        case let (.serverError(lhsCode, lhsMsg), .serverError(rhsCode, rhsMsg)):
            return lhsCode == rhsCode && lhsMsg == rhsMsg
        case (.invalidURL, .invalidURL):
            return true
        case let (.jsonParseError(lhs), .jsonParseError(rhs)):
            return lhs == rhs
        case let (.unknown(lhs), .unknown(rhs)):
            return lhs == rhs
        default:
            return false
        }
    }
}
