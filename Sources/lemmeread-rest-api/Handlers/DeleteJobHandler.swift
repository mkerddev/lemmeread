import Foundation
import Hummingbird

/// Response for delete operations
struct DeleteResponse: Codable, Sendable {
    let taskId: String
    let message: String
}

/// Handler for DELETE /api/v1/jobs/:id - Delete a job by task ID
struct DeleteJobHandler {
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

        // Attempt to delete task
        let deleted = try await dbService.deleteTask(taskId: taskId)

        if deleted {
            // Return successful response
            let deleteResponse = DeleteResponse(taskId: taskId, message: "Task deleted successfully")
            let successResponse = APIResponse.success(deleteResponse)
            let encoder = JSONEncoder()
            let responseData = try encoder.encode(successResponse)

            var response = Response(status: .ok)
            response.headers[.contentType] = "application/json"
            response.body = .init(byteBuffer: .init(data: responseData))
            return response
        } else {
            // Task not found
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
    }
}
