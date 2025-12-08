import Foundation
import Hummingbird

/// Handler for GET /api/v1/jobs/:id - Retrieve a single job by task ID
struct JobByIdHandler {
    let dbService: DatabaseService

    func handle(request: Request, context: some RequestContext) async throws -> Response {
        // Extract task ID from path parameter
        guard let taskId = context.parameters.get("id", as: String.self) else {
            let errorResponse = APIResponse<EmptyResponse>.failure(
                APIError(code: "INVALID_REQUEST", message: "Missing task ID in request path")
            )
            let encoder = JSONEncoder()
            let responseData = try encoder.encode(errorResponse)

            var response = Response(status: .badRequest)
            response.headers[.contentType] = "application/json"
            response.body = .init(byteBuffer: .init(data: responseData))
            return response
        }

        // Retrieve task from database
        guard let task = try await dbService.getTaskById(taskId: taskId) else {
            let errorResponse = APIResponse<EmptyResponse>.failure(
                APIError(code: "NOT_FOUND", message: "Task not found")
            )
            let encoder = JSONEncoder()
            let responseData = try encoder.encode(errorResponse)

            var response = Response(status: .notFound)
            response.headers[.contentType] = "application/json"
            response.body = .init(byteBuffer: .init(data: responseData))
            return response
        }

        // Return successful response
        let successResponse = APIResponse.success(task)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let responseData = try encoder.encode(successResponse)

        var response = Response(status: .ok)
        response.headers[.contentType] = "application/json"
        response.body = .init(byteBuffer: .init(data: responseData))
        return response
    }
}
