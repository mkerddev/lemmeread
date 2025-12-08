import Foundation
import Hummingbird

/// Request body for POST /api/v1/summarize
struct SummarizeRequest: Codable {
    let videoUrl: String

    enum CodingKeys: String, CodingKey {
        case videoUrl = "video_url"
    }
}

/// Handler for POST /api/v1/summarize endpoint
struct SummarizeHandler {
    let videoExtractor: VideoIDExtractor
    let dbService: DatabaseService
    let orchestrator: BackgroundJobOrchestrator

    /// Handle POST request to summarize a YouTube video
    func handle(request: Request, context: some RequestContext) async throws -> Response {
        // Parse request body
        guard let body = try? await request.decode(as: SummarizeRequest.self, context: context) else {
            let errorResponse = APIResponse<EmptyResponse>.failure(
                APIError(code: "INVALID_REQUEST", message: "Invalid request body. Expected 'video_url' field.")
            )
            var response = Response(status: .badRequest)
            response.headers[.contentType] = "application/json"
            response.body = .init(byteBuffer: .init(data: try JSONEncoder().encode(errorResponse)))
            return response
        }

        // Extract video ID
        let videoId: String
        do {
            videoId = try videoExtractor.extractVideoID(from: body.videoUrl)
        } catch {
            let errorResponse = APIResponse<EmptyResponse>.failure(
                APIError(code: "INVALID_URL", message: "Could not extract video ID from URL. Ensure it's a valid YouTube URL.")
            )
            var response = Response(status: .badRequest)
            response.headers[.contentType] = "application/json"
            response.body = .init(byteBuffer: .init(data: try JSONEncoder().encode(errorResponse)))
            return response
        }

        // Check for duplicate (queued, downloading, or summarizing)
        if let existingTask = try await dbService.findTask(
            videoId: videoId,
            statuses: [.pending, .downloading, .summarizing]
        ) {
            // Return existing task
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let responseData = try encoder.encode(existingTask)
            var response = Response(status: .accepted)
            response.headers[.contentType] = "application/json"
            response.body = .init(byteBuffer: .init(data: responseData))
            return response
        }

        // Create new task
        let taskId = UUID().uuidString
        try await dbService.createTask(
            taskId: taskId,
            videoUrl: body.videoUrl,
            videoId: videoId
        )

        // Spawn background job
        Task {
            await orchestrator.processTask(taskId: taskId, videoId: videoId)
        }

        // Retrieve created task and return
        if let task = try await dbService.findTask(videoId: videoId, statuses: [.pending]) {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let responseData = try encoder.encode(task)
            var response = Response(status: .accepted)
            response.headers[.contentType] = "application/json"
            response.body = .init(byteBuffer: .init(data: responseData))
            return response
        }

        // Fallback error
        let errorResponse = APIResponse<EmptyResponse>.failure(
            APIError(code: "SERVER_ERROR", message: "Failed to create task.")
        )
        var response = Response(status: .internalServerError)
        response.headers[.contentType] = "application/json"
        response.body = .init(byteBuffer: .init(data: try JSONEncoder().encode(errorResponse)))
        return response
    }
}
