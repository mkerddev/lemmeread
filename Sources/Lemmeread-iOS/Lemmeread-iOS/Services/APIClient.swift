import Foundation

/// Protocol defining network operations for API communication
protocol APIClient: Sendable {
    /// Perform a GET request and decode the response
    func get<T: Decodable>(_ endpoint: String) async throws -> T

    /// Perform a POST request with encoded body and decode the response
    func post<T: Decodable>(_ endpoint: String, body: Encodable) async throws -> T

    /// Perform a DELETE request
    func delete(_ endpoint: String) async throws

    /// Perform a POST request with JSON body string (for flexibility)
    func postJSON<T: Decodable>(_ endpoint: String, body: String) async throws -> T
}

// MARK: - Convenience Extensions

extension APIClient {
    /// Convenience method for POST without response body
    func post(_ endpoint: String, body: Encodable) async throws {
        let _: EmptyResponse = try await post(endpoint, body: body)
    }

    /// Convenience method for GET without decoding (status check)
    func getVoid(_ endpoint: String) async throws {
        let _: EmptyResponse = try await get(endpoint)
    }
}

/// Empty response body for endpoints that return no content or whose response we ignore
struct EmptyResponse: Codable {}
