import Foundation
import Hummingbird

/// Response for delete transcript operations
struct DeleteTranscriptResponse: Codable, Sendable {
    let transcriptId: String
    let message: String
}

/// Handler for DELETE /api/v1/transcripts/:id - Delete a transcript by transcript ID
struct DeleteTranscriptHandler {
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

        // Attempt to delete transcript
        let deleted = try await dbService.deleteTranscript(transcriptId: transcriptId)

        if deleted {
            // Return successful response
            let deleteResponse = DeleteTranscriptResponse(transcriptId: transcriptId, message: "Transcript deleted successfully")
            let successResponse = APIResponse.success(deleteResponse)
            let encoder = JSONEncoder()
            let responseData = try encoder.encode(successResponse)

            var response = Response(status: .ok)
            response.headers[.contentType] = "application/json"
            response.body = .init(byteBuffer: .init(data: responseData))
            return response
        } else {
            // Transcript not found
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
    }
}
