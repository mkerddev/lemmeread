import Foundation
import Hummingbird

@main
struct LemmereadAPI {
    static func main() async throws {
        // Initialize services
        let dbService = try DatabaseService()
        let cliService = CLIServiceImpl()
        let videoExtractor = VideoIDExtractor()
        let orchestrator = BackgroundJobOrchestrator(cliService: cliService, dbService: dbService)

        // Initialize handlers
        let summarizeHandler = SummarizeHandler(
            videoExtractor: videoExtractor,
            dbService: dbService,
            orchestrator: orchestrator
        )
        let jobsHandler = JobsHandler(dbService: dbService)
        let transcriptsHandler = TranscriptsHandler(dbService: dbService)
        let jobByIdHandler = JobByIdHandler(dbService: dbService)
        let deleteJobHandler = DeleteJobHandler(dbService: dbService)
        let transcriptByIdHandler = TranscriptByIdHandler(dbService: dbService)
        let deleteTranscriptHandler = DeleteTranscriptHandler(dbService: dbService)

        let router = Router()

        // Health check endpoint
        router.get("/health") { _, _ -> String in
            return "OK"
        }

        // API v1 routes
        let apiV1 = router.group("api/v1")
        apiV1.post("summarize", use: summarizeHandler.handle)
        apiV1.get("jobs", use: jobsHandler.handle)
        apiV1.get("jobs/:id", use: jobByIdHandler.handle)
        apiV1.delete("jobs/:id", use: deleteJobHandler.handle)
        apiV1.get("transcripts", use: transcriptsHandler.handle)
        apiV1.get("transcripts/:id", use: transcriptByIdHandler.handle)
        apiV1.delete("transcripts/:id", use: deleteTranscriptHandler.handle)

        let app = Application(
            router: router,
            configuration: .init(
                address: .hostname("0.0.0.0", port: 8080)
            )
        )

        try await app.runService()
    }
}
