import Foundation
@testable import Lemmeread_iOS

/// Mock implementation of APIClient for testing without real network calls
class MockAPIClient: APIClient, @unchecked Sendable {
    var mockResponses: [String: MockResponse] = [:]
    var mockError: APIError?
    var lastRequestEndpoint: String?
    var requestCount: [String: Int] = [:]
    var shouldFail: Bool = false
    var deleteCalled: Bool = false

    struct MockResponse {
        let data: Data
        let statusCode: Int = 200
    }

    // MARK: - Configuration Methods

    /// Set a mock response for an endpoint
    func setMockResponse<T: Encodable>(_ response: T, for endpoint: String) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(response)
        mockResponses[endpoint] = MockResponse(data: data)
    }

    /// Set an error to be thrown for the next request
    func setMockError(_ error: APIError) {
        mockError = error
    }

    /// Clear all mock responses
    func clearMocks() {
        mockResponses.removeAll()
        mockError = nil
        lastRequestEndpoint = nil
        requestCount.removeAll()
    }

    // MARK: - APIClient Implementation

    func get<T: Decodable>(_ endpoint: String) async throws -> T {
        recordRequest(endpoint)

        if shouldFail {
            throw APIError.networkFailure("Mock network failure")
        }

        if let error = mockError {
            mockError = nil
            throw error
        }

        guard let response = mockResponses[endpoint] else {
            throw APIError.unknown("No mock response configured for \(endpoint)")
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        do {
            return try decoder.decode(T.self, from: response.data)
        } catch {
            throw APIError.jsonParseError(error.localizedDescription)
        }
    }

    func post<T: Decodable>(_ endpoint: String, body: Encodable) async throws -> T {
        recordRequest(endpoint)

        if let error = mockError {
            mockError = nil
            throw error
        }

        // For testing, POST requests typically return a modified version of the request
        // or a success response. Default to getting from mockResponses or returning a placeholder
        guard let response = mockResponses[endpoint] else {
            throw APIError.unknown("No mock response configured for \(endpoint)")
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        do {
            return try decoder.decode(T.self, from: response.data)
        } catch {
            throw APIError.jsonParseError(error.localizedDescription)
        }
    }

    func postJSON<T: Decodable>(_ endpoint: String, body: String) async throws -> T {
        recordRequest(endpoint)

        if let error = mockError {
            mockError = nil
            throw error
        }

        guard let response = mockResponses[endpoint] else {
            throw APIError.unknown("No mock response configured for \(endpoint)")
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        do {
            return try decoder.decode(T.self, from: response.data)
        } catch {
            throw APIError.jsonParseError(error.localizedDescription)
        }
    }

    func delete(_ endpoint: String) async throws {
        recordRequest(endpoint)
        deleteCalled = true

        if shouldFail {
            throw APIError.networkFailure("Mock network failure")
        }

        if let error = mockError {
            mockError = nil
            throw error
        }

        // DELETE typically returns empty response - just verify endpoint exists
        if mockResponses[endpoint] == nil {
            // For delete, we don't require a mock response - just record the request
        }
    }

    // MARK: - Request Tracking

    private func recordRequest(_ endpoint: String) {
        lastRequestEndpoint = endpoint
        requestCount[endpoint, default: 0] += 1
    }

    /// Check if an endpoint was called
    func wasCalled(_ endpoint: String) -> Bool {
        requestCount[endpoint] ?? 0 > 0
    }

    /// Get number of times an endpoint was called
    func callCount(_ endpoint: String) -> Int {
        requestCount[endpoint] ?? 0
    }
}
