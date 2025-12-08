-- Database schema for lemmeread REST API
-- SQLite version

-- Table: queued_tasks
-- Stores job submission records with status tracking
CREATE TABLE IF NOT EXISTS queued_tasks (
    task_id TEXT PRIMARY KEY NOT NULL,
    video_url TEXT NOT NULL,
    video_id TEXT NOT NULL,
    status TEXT NOT NULL CHECK(status IN ('pending', 'downloading', 'summarizing', 'completed', 'failed')),
    error_reason TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Index for efficient duplicate detection (video_id + status)
CREATE INDEX IF NOT EXISTS idx_video_id_status ON queued_tasks(video_id, status);

-- Index for efficient status queries
CREATE INDEX IF NOT EXISTS idx_status ON queued_tasks(status);

-- Table: transcripts
-- Stores downloaded transcripts and summaries
CREATE TABLE IF NOT EXISTS transcripts (
    transcript_id TEXT PRIMARY KEY NOT NULL,
    task_id TEXT NOT NULL,
    video_id TEXT NOT NULL,
    raw_transcript TEXT NOT NULL,
    summary TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    FOREIGN KEY (task_id) REFERENCES queued_tasks(task_id) ON DELETE CASCADE
);

-- Index for efficient task_id lookups
CREATE INDEX IF NOT EXISTS idx_task_id ON transcripts(task_id);

-- Index for efficient video_id lookups
CREATE INDEX IF NOT EXISTS idx_video_id ON transcripts(video_id);
