import Foundation
import Hummingbird

/// Handler for GET /api/v1/jobs endpoint
struct JobsHandler {
    let dbService: DatabaseService

    /// Handle GET request to retrieve all queued jobs
    func handle(request: Request, context: some RequestContext) async throws -> Response {
        // Get all tasks from database
        let tasks = try await dbService.getAllTasks()

        // Encode and return
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let responseData = try encoder.encode(tasks)

        var response = Response(status: .ok)
        response.headers[.contentType] = "application/json"
        response.body = .init(byteBuffer: .init(data: responseData))
        return response
    }
}
