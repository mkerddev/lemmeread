import Foundation
import Hummingbird

/// Handler for GET /api/v1/transcripts endpoint
struct TranscriptsHandler {
    let dbService: DatabaseService

    /// Handle GET request to retrieve all completed transcripts
    func handle(request: Request, context: some RequestContext) async throws -> Response {
        // Get all transcripts from database
        let transcripts = try await dbService.getAllTranscripts()

        // Encode and return
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let responseData = try encoder.encode(transcripts)

        var response = Response(status: .ok)
        response.headers[.contentType] = "application/json"
        response.body = .init(byteBuffer: .init(data: responseData))
        return response
    }
}
