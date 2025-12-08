# Data Model: REST API Database Schema

## Overview
The REST API uses SQLite for persistent storage of job queue state and completed transcripts. The schema consists of two main tables with a foreign key relationship.

## Schema Version
v1 (Initial schema)

## Tables

### queued_tasks
Stores job submission records with status tracking for background processing.

```sql
CREATE TABLE queued_tasks (
    task_id TEXT PRIMARY KEY NOT NULL,
    video_url TEXT NOT NULL,
    video_id TEXT NOT NULL,
    status TEXT NOT NULL CHECK(status IN ('pending', 'downloading', 'summarizing', 'completed', 'failed')),
    error_reason TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);
```

**Columns:**
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| task_id | TEXT | PRIMARY KEY, NOT NULL | UUID for task identification |
| video_url | TEXT | NOT NULL | Original YouTube URL from request |
| video_id | TEXT | NOT NULL | Extracted YouTube video ID |
| status | TEXT | NOT NULL, CHECK constraint | Current task status (see enum below) |
| error_reason | TEXT | NULL | Error description if status='failed' |
| created_at | TEXT (ISO8601) | NOT NULL, DEFAULT now | Task creation timestamp |
| updated_at | TEXT (ISO8601) | NOT NULL, DEFAULT now | Last status update timestamp |

**Status Enum Values:**
- `pending`: Queued, not yet started
- `downloading`: Transcript download in progress
- `summarizing`: Summarization in progress
- `completed`: Successfully finished
- `failed`: Failed with error

**Indexes:**
```sql
CREATE INDEX idx_video_id_status ON queued_tasks(video_id, status);
CREATE INDEX idx_status ON queued_tasks(status);
```

**Purpose:**
- `idx_video_id_status`: Efficient duplicate detection (find existing task for same video)
- `idx_status`: Fast filtering by status for queue management

---

### transcripts
Stores downloaded transcripts and AI-generated summaries.

```sql
CREATE TABLE transcripts (
    transcript_id TEXT PRIMARY KEY NOT NULL,
    task_id TEXT NOT NULL,
    video_id TEXT NOT NULL,
    raw_transcript TEXT NOT NULL,
    summary TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    FOREIGN KEY (task_id) REFERENCES queued_tasks(task_id) ON DELETE CASCADE
);
```

**Columns:**
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| transcript_id | TEXT | PRIMARY KEY, NOT NULL | UUID for transcript identification |
| task_id | TEXT | NOT NULL, FOREIGN KEY | Associated task ID (links to queued_tasks) |
| video_id | TEXT | NOT NULL | YouTube video ID (denormalized for convenience) |
| raw_transcript | TEXT | NOT NULL | Full downloaded transcript text |
| summary | TEXT | NOT NULL | AI-generated summary |
| created_at | TEXT (ISO8601) | NOT NULL, DEFAULT now | Transcript creation timestamp |

**Indexes:**
```sql
CREATE INDEX idx_task_id ON transcripts(task_id);
CREATE INDEX idx_video_id ON transcripts(video_id);
```

**Purpose:**
- `idx_task_id`: Fast lookup of transcript by task ID
- `idx_video_id`: Fast lookup of transcript by video ID

**Foreign Key Behavior:**
- `ON DELETE CASCADE`: When a task is deleted, associated transcript is also deleted

---

## Entity Relationships

```
queued_tasks (1) ----< (0..1) transcripts
```

- One task can have zero or one transcript
- A transcript always belongs to exactly one task
- Cascade delete: removing a task removes its transcript

---

## Query Patterns

### Duplicate Detection (High Frequency)
```sql
SELECT * FROM queued_tasks
WHERE video_id = ?
AND status IN ('pending', 'downloading', 'summarizing')
LIMIT 1;
```
**Performance**: O(log n) via `idx_video_id_status`

### Retrieve All Jobs (Medium Frequency)
```sql
SELECT * FROM queued_tasks ORDER BY created_at DESC;
```
**Performance**: O(n) full table scan; acceptable for MVP (<1000 records target)

### Retrieve All Transcripts (Low Frequency)
```sql
SELECT * FROM transcripts ORDER BY created_at DESC;
```
**Performance**: O(n) full table scan; acceptable for MVP (<10000 records target)

### Update Task Status (High Frequency)
```sql
UPDATE queued_tasks
SET status = ?, error_reason = ?, updated_at = datetime('now')
WHERE task_id = ?;
```
**Performance**: O(1) via PRIMARY KEY lookup

---

## Data Types & Encoding

### UUIDs
- Format: RFC 4122 (e.g., `550e8400-e29b-41d4-a716-446655440000`)
- Generated in Swift via `UUID().uuidString`

### Timestamps
- Format: ISO8601 (e.g., `2025-12-08T23:30:00Z`)
- SQLite stores as TEXT via `datetime('now')`
- Swift encodes/decodes via `ISO8601DateFormatter`

### Text Fields
- Encoding: UTF-8
- No length limits enforced (SQLite TEXT is variable length)
- `raw_transcript` can be large (several KB for long videos)

---

## Migration Strategy

### Current Version: v1
Migrations managed by `DatabaseMigrator` in `Migrations.swift`. All schema creation is idempotent via `IF NOT EXISTS`.

### Future Migrations (v2+)
To add new fields or tables:
1. Register new migration in `Migrations.swift`:
```swift
migrator.registerMigration("v2_add_feature") { db in
    try db.execute(sql: "ALTER TABLE queued_tasks ADD COLUMN new_field TEXT")
}
```
2. Migrations run automatically on database initialization
3. Migration state tracked in SQLite `grdb_migrations` table

---

## Database File Location

**Default**: `lemmeread.db` in working directory
**Override**: Pass custom path to `DatabaseService(path:)` initializer

**Backup Considerations:**
- Database file can be copied while API is running (SQLite handles file locks)
- Consider periodic backups for production deployments
- No sensitive data stored (all YouTube content is public)

---

## Performance Characteristics

**Read Performance:**
- Tasks list: <2s for 1000 records (target met with table scans)
- Transcripts list: <2s for 10000 records (target met with table scans)
- Single task lookup: <1ms (PRIMARY KEY or indexed lookup)

**Write Performance:**
- Insert task: <1ms
- Update status: <1ms
- Insert transcript: ~10ms (large TEXT field)

**Concurrency:**
- SQLite supports multiple concurrent readers
- Writes are serialized (single writer at a time)
- GRDB handles transaction management automatically

---

## Schema Evolution Notes

### Considered but Deferred:
- **Pagination**: Not needed for MVP (dataset size targets met without it)
- **Retention Policy**: No automatic cleanup; manual database maintenance recommended
- **Task Priority**: All tasks processed FIFO; priority queue deferred to v2
- **User Association**: No authentication in MVP; user_id field deferred to v2
