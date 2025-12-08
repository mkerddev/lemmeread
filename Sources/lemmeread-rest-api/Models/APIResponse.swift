import Foundation

/// Generic API response wrapper for consistent error handling
struct APIResponse<T: Codable & Sendable>: Codable, Sendable {
    let success: Bool
    let data: T?
    let error: APIError?

    static func success(_ data: T) -> APIResponse<T> {
        return APIResponse(success: true, data: data, error: nil)
    }

    static func failure(_ error: APIError) -> APIResponse<T> {
        return APIResponse(success: false, data: nil, error: error)
    }
}

/// API error structure
struct APIError: Codable, Sendable {
    let code: String
    let message: String
}

/// Empty response type for success responses without data
struct EmptyResponse: Codable, Sendable {}
