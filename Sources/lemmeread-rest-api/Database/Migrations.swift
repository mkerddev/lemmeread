import Foundation
import GRDB

/// Manages database schema migrations
actor Migrations {
    private let dbQueue: DatabaseQueue

    init(dbQueue: DatabaseQueue) {
        self.dbQueue = dbQueue
    }

    /// Run all pending migrations
    func migrate() async throws {
        var migrator = DatabaseMigrator()

        // Migration v1: Initial schema
        migrator.registerMigration("v1_initial_schema") { db in
                // Create queued_tasks table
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

                // Create indexes for queued_tasks
                try db.execute(sql: """
                    CREATE INDEX IF NOT EXISTS idx_video_id_status ON queued_tasks(video_id, status)
                    """)

                try db.execute(sql: """
                    CREATE INDEX IF NOT EXISTS idx_status ON queued_tasks(status)
                    """)

                // Create transcripts table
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

                // Create indexes for transcripts
                try db.execute(sql: """
                    CREATE INDEX IF NOT EXISTS idx_task_id ON transcripts(task_id)
                    """)

                try db.execute(sql: """
                    CREATE INDEX IF NOT EXISTS idx_video_id ON transcripts(video_id)
                    """)
        }

        // Run migrations on dbQueue directly
        try migrator.migrate(dbQueue)
    }
}
