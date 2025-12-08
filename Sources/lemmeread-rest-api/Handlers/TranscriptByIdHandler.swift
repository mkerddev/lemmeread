import Foundation
import Hummingbird

/// Handler for GET /api/v1/transcripts/:id - Retrieve a single transcript by transcript ID
struct TranscriptByIdHandler {
    let dbService: DatabaseService

    func handle(request: Request, context: some RequestContext) async throws -> Response {
        // Extract transcript ID from path parameter
        guard let transcriptId = context.parameters.get("id", as: String.self) else {
            let errorResponse = APIResponse<EmptyResponse>.failure(
                APIError(code: "INVALID_REQUEST", message: "Missing transcript ID in request path")
            )
            let encoder = JSONEncoder()
            let responseData = try encoder.encode(errorResponse)

            var response = Response(status: .badRequest)
            response.headers[.contentType] = "application/json"
            response.body = .init(byteBuffer: .init(data: responseData))
            return response
        }

        // Retrieve transcript from database
        guard let transcript = try await dbService.getTranscriptById(transcriptId: transcriptId) else {
            let errorResponse = APIResponse<EmptyResponse>.failure(
                APIError(code: "NOT_FOUND", message: "Transcript not found")
            )
            let encoder = JSONEncoder()
            let responseData = try encoder.encode(errorResponse)

            var response = Response(status: .notFound)
            response.headers[.contentType] = "application/json"
            response.body = .init(byteBuffer: .init(data: responseData))
            return response
        }

        // Return successful response
        let successResponse = APIResponse.success(transcript)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let responseData = try encoder.encode(successResponse)

        var response = Response(status: .ok)
        response.headers[.contentType] = "application/json"
        response.body = .init(byteBuffer: .init(data: responseData))
        return response
    }
}
