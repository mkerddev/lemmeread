import Foundation

/// URLSession-based implementation of APIClient protocol
final class URLSessionAPIClient: APIClient, @unchecked Sendable {
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    // MARK: - Initialization

    init(session: URLSession = .shared) {
        self.session = session

        // Configure JSON decoder to handle ISO 8601 dates
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601

        // Configure JSON encoder
        self.encoder = JSONEncoder()
        self.encoder.dateEncodingStrategy = .iso8601
    }

    // MARK: - APIClient Implementation

    func get<T: Decodable>(_ endpoint: String) async throws -> T {
        let url = try buildURL(for: endpoint)
        let request = try buildRequest(url: url, method: "GET")

        return try await performRequest(request)
    }

    func post<T: Decodable>(_ endpoint: String, body: Encodable) async throws -> T {
        let url = try buildURL(for: endpoint)
        var request = try buildRequest(url: url, method: "POST")

        // Encode body
        let encodedBody = try encoder.encode(body)
        request.httpBody = encodedBody

        return try await performRequest(request)
    }

    func postJSON<T: Decodable>(_ endpoint: String, body: String) async throws -> T {
        let url = try buildURL(for: endpoint)
        var request = try buildRequest(url: url, method: "POST")
        request.httpBody = body.data(using: .utf8)

        return try await performRequest(request)
    }

    func delete(_ endpoint: String) async throws {
        let url = try buildURL(for: endpoint)
        let request = try buildRequest(url: url, method: "DELETE")

        let (_, response) = try await session.data(for: request)
        try validateResponse(response)
    }

    // MARK: - Private Helpers

    private func buildURL(for endpoint: String) throws -> URL {
        let urlString = Constants.apiBaseURL + endpoint
        guard let url = URL(string: urlString) else {
            throw APIError.unknown("Invalid URL: \(urlString)")
        }
        return url
    }

    private func buildRequest(url: URL, method: String) throws -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = Constants.requestTimeout
        return request
    }

    private func performRequest<T: Decodable>(_ request: URLRequest) async throws -> T {
        do {
            let (data, response) = try await session.data(for: request)
            try validateResponse(response)

            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw APIError.jsonParseError(error.localizedDescription)
            }
        } catch let error as APIError {
            throw error
        } catch let error as URLError {
            throw mapURLError(error)
        } catch {
            throw APIError.unknown(error.localizedDescription)
        }
    }

    private func validateResponse(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.unknown("Invalid response type")
        }

        switch httpResponse.statusCode {
        case 200...299:
            // Success
            break
        case 400:
            // Bad request - likely invalid URL
            throw APIError.invalidURL
        case 500...599:
            // Server error
            let errorMessage = HTTPURLResponse.localizedString(forStatusCode: httpResponse.statusCode)
            throw APIError.serverError(httpResponse.statusCode, errorMessage)
        default:
            // Other errors
            let errorMessage = HTTPURLResponse.localizedString(forStatusCode: httpResponse.statusCode)
            throw APIError.unknown(errorMessage)
        }
    }

    private func mapURLError(_ error: URLError) -> APIError {
        switch error.code {
        case .timedOut, .networkConnectionLost, .notConnectedToInternet:
            return APIError.networkFailure(error.localizedDescription)
        default:
            return APIError.networkFailure(error.localizedDescription)
        }
    }
}

// MARK: - Singleton Access

extension URLSessionAPIClient {
    /// Shared URLSession API client instance
    static let shared = URLSessionAPIClient()
}
