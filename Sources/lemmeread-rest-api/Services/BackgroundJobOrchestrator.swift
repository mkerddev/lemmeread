import Foundation

/// Orchestrates background job execution for video transcript download and summarization
actor BackgroundJobOrchestrator {
    private let cliService: CLIService
    private let dbService: DatabaseService

    init(cliService: CLIService, dbService: DatabaseService) {
        self.cliService = cliService
        self.dbService = dbService
    }

    /// Process a queued task: download transcript, summarize, and store results
    func processTask(taskId: String, videoId: String) async {
        do {
            // Update status to downloading
            try await dbService.updateTaskStatus(taskId: taskId, status: .downloading)

            // Download transcript
            let transcriptPath = try await cliService.downloadTranscript(videoID: videoId)

            // Update status to summarizing
            try await dbService.updateTaskStatus(taskId: taskId, status: .summarizing)

            // Summarize transcript
            let summary = try await cliService.summarizeTranscript(filePath: transcriptPath)

            // Read raw transcript
            let rawTranscript = try String(contentsOfFile: transcriptPath, encoding: .utf8)

            // Store transcript and summary
            let transcriptId = UUID().uuidString
            try await dbService.createTranscript(
                transcriptId: transcriptId,
                taskId: taskId,
                videoId: videoId,
                rawTranscript: rawTranscript,
                summary: summary
            )

            // Update status to completed
            try await dbService.updateTaskStatus(taskId: taskId, status: .completed)

            // Clean up temporary transcript file
            try? FileManager.default.removeItem(atPath: transcriptPath)

        } catch let error as CLIError {
            // Handle CLI errors
            try? await dbService.updateTaskStatus(
                taskId: taskId,
                status: .failed,
                errorReason: error.description
            )
        } catch {
            // Handle other errors
            try? await dbService.updateTaskStatus(
                taskId: taskId,
                status: .failed,
                errorReason: "Unknown error: \(error.localizedDescription)"
            )
        }
    }
}
