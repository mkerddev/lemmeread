import Foundation
import GRDB

/// Database record for queued_tasks table
struct QueuedTaskRecord: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "queued_tasks"

    var taskId: String
    var videoUrl: String
    var videoId: String
    var status: String
    var errorReason: String?
    var createdAt: String
    var updatedAt: String

    enum Columns {
        static let taskId = Column(CodingKeys.taskId)
        static let videoUrl = Column(CodingKeys.videoUrl)
        static let videoId = Column(CodingKeys.videoId)
        static let status = Column(CodingKeys.status)
        static let errorReason = Column(CodingKeys.errorReason)
        static let createdAt = Column(CodingKeys.createdAt)
        static let updatedAt = Column(CodingKeys.updatedAt)
    }

    enum CodingKeys: String, CodingKey {
        case taskId = "task_id"
        case videoUrl = "video_url"
        case videoId = "video_id"
        case status
        case errorReason = "error_reason"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    func toQueuedTask() -> QueuedTask? {
        guard let status = TaskStatus(rawValue: status),
              let createdDate = ISO8601DateFormatter().date(from: createdAt),
              let updatedDate = ISO8601DateFormatter().date(from: updatedAt) else {
            return nil
        }

        return QueuedTask(
            taskId: taskId,
            videoId: videoId,
            videoUrl: videoUrl,
            status: status,
            errorReason: errorReason,
            createdAt: createdDate,
            updatedAt: updatedDate
        )
    }
}

/// Database record for transcripts table
struct TranscriptRecord: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "transcripts"

    var transcriptId: String
    var taskId: String
    var videoId: String
    var rawTranscript: String
    var summary: String
    var createdAt: String

    enum Columns {
        static let transcriptId = Column(CodingKeys.transcriptId)
        static let taskId = Column(CodingKeys.taskId)
        static let videoId = Column(CodingKeys.videoId)
        static let rawTranscript = Column(CodingKeys.rawTranscript)
        static let summary = Column(CodingKeys.summary)
        static let createdAt = Column(CodingKeys.createdAt)
    }

    enum CodingKeys: String, CodingKey {
        case transcriptId = "transcript_id"
        case taskId = "task_id"
        case videoId = "video_id"
        case rawTranscript = "raw_transcript"
        case summary
        case createdAt = "created_at"
    }

    func toTranscript() -> Transcript? {
        guard let createdDate = ISO8601DateFormatter().date(from: createdAt) else {
            return nil
        }

        return Transcript(
            transcriptId: transcriptId,
            taskId: taskId,
            videoId: videoId,
            rawTranscript: rawTranscript,
            summary: summary,
            createdAt: createdDate
        )
    }
}

/// Service for database operations using GRDB
actor DatabaseService {
    private let dbQueue: DatabaseQueue
    private let dateFormatter: ISO8601DateFormatter

    init(path: String = "lemmeread.db") throws {
        self.dbQueue = try DatabaseQueue(path: path)
        self.dateFormatter = ISO8601DateFormatter()

        // Run migrations synchronously during initialization
        var migrator = DatabaseMigrator()

        migrator.registerMigration("v1_initial_schema") { db in
            try db.execute(sql: """
                CREATE TABLE IF NOT EXISTS queued_tasks (
                    task_id TEXT PRIMARY KEY NOT NULL,
                    video_url TEXT NOT NULL,
                    video_id TEXT NOT NULL,
                    status TEXT NOT NULL CHECK(status IN ('pending', 'downloading', 'summarizing', 'completed', 'failed')),
                    error_reason TEXT,
                    created_at TEXT NOT NULL DEFAULT (datetime('now')),
                    updated_at TEXT NOT NULL DEFAULT (datetime('now'))
                )
                """)

            try db.execute(sql: """
                CREATE INDEX IF NOT EXISTS idx_video_id_status ON queued_tasks(video_id, status)
                """)

            try db.execute(sql: """
                CREATE INDEX IF NOT EXISTS idx_status ON queued_tasks(status)
                """)

            try db.execute(sql: """
                CREATE TABLE IF NOT EXISTS transcripts (
                    transcript_id TEXT PRIMARY KEY NOT NULL,
                    task_id TEXT NOT NULL,
                    video_id TEXT NOT NULL,
                    raw_transcript TEXT NOT NULL,
                    summary TEXT NOT NULL,
                    created_at TEXT NOT NULL DEFAULT (datetime('now')),
                    FOREIGN KEY (task_id) REFERENCES queued_tasks(task_id) ON DELETE CASCADE
                )
                """)

            try db.execute(sql: """
                CREATE INDEX IF NOT EXISTS idx_task_id ON transcripts(task_id)
                """)

            try db.execute(sql: """
                CREATE INDEX IF NOT EXISTS idx_video_id ON transcripts(video_id)
                """)
        }

        try migrator.migrate(dbQueue)
    }

    // MARK: - QueuedTask Operations

    /// Create a new queued task
    func createTask(taskId: String, videoUrl: String, videoId: String) async throws {
        let now = dateFormatter.string(from: Date())
        let record = QueuedTaskRecord(
            taskId: taskId,
            videoUrl: videoUrl,
            videoId: videoId,
            status: TaskStatus.pending.rawValue,
            errorReason: nil,
            createdAt: now,
            updatedAt: now
        )

        try await dbQueue.write { db in
            try record.insert(db)
        }
    }

    /// Find task by video ID and status
    func findTask(videoId: String, statuses: [TaskStatus]) async throws -> QueuedTask? {
        let statusStrings = statuses.map { $0.rawValue }

        let record = try await dbQueue.read { db in
            try QueuedTaskRecord
                .filter(QueuedTaskRecord.Columns.videoId == videoId)
                .filter(statusStrings.contains(QueuedTaskRecord.Columns.status))
                .fetchOne(db)
        }

        return record?.toQueuedTask()
    }

    /// Get all queued tasks
    func getAllTasks() async throws -> [QueuedTask] {
        let records = try await dbQueue.read { db in
            try QueuedTaskRecord.fetchAll(db)
        }

        return records.compactMap { $0.toQueuedTask() }
    }

    /// Update task status
    func updateTaskStatus(taskId: String, status: TaskStatus, errorReason: String? = nil) async throws {
        let now = dateFormatter.string(from: Date())

        try await dbQueue.write { db in
            try db.execute(
                sql: "UPDATE queued_tasks SET status = ?, error_reason = ?, updated_at = ? WHERE task_id = ?",
                arguments: [status.rawValue, errorReason, now, taskId]
            )
        }
    }

    // MARK: - Transcript Operations

    /// Create a new transcript
    func createTranscript(
        transcriptId: String,
        taskId: String,
        videoId: String,
        rawTranscript: String,
        summary: String
    ) async throws {
        let now = dateFormatter.string(from: Date())
        let record = TranscriptRecord(
            transcriptId: transcriptId,
            taskId: taskId,
            videoId: videoId,
            rawTranscript: rawTranscript,
            summary: summary,
            createdAt: now
        )

        try await dbQueue.write { db in
            try record.insert(db)
        }
    }

    /// Get all transcripts
    func getAllTranscripts() async throws -> [Transcript] {
        let records = try await dbQueue.read { db in
            try TranscriptRecord.fetchAll(db)
        }

        return records.compactMap { $0.toTranscript() }
    }

    /// Get transcript by task ID
    func getTranscript(taskId: String) async throws -> Transcript? {
        let record = try await dbQueue.read { db in
            try TranscriptRecord
                .filter(TranscriptRecord.Columns.taskId == taskId)
                .fetchOne(db)
        }

        return record?.toTranscript()
    }

    /// Get task by ID
    func getTaskById(taskId: String) async throws -> QueuedTask? {
        let record = try await dbQueue.read { db in
            try QueuedTaskRecord
                .filter(QueuedTaskRecord.Columns.taskId == taskId)
                .fetchOne(db)
        }

        return record?.toQueuedTask()
    }

    /// Delete task by ID
    func deleteTask(taskId: String) async throws -> Bool {
        let deleted = try await dbQueue.write { db in
            try QueuedTaskRecord
                .filter(QueuedTaskRecord.Columns.taskId == taskId)
                .deleteAll(db)
        }

        return deleted > 0
    }

    /// Get transcript by transcript ID
    func getTranscriptById(transcriptId: String) async throws -> Transcript? {
        let record = try await dbQueue.read { db in
            try TranscriptRecord
                .filter(TranscriptRecord.Columns.transcriptId == transcriptId)
                .fetchOne(db)
        }

        return record?.toTranscript()
    }

    /// Delete transcript by ID
    func deleteTranscript(transcriptId: String) async throws -> Bool {
        let deleted = try await dbQueue.write { db in
            try TranscriptRecord
                .filter(TranscriptRecord.Columns.transcriptId == transcriptId)
                .deleteAll(db)
        }

        return deleted > 0
    }
}
