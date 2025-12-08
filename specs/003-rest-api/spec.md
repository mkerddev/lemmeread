# Feature Specification: REST API for iOS Client

**Feature Branch**: `003-rest-api`
**Created**: 2025-12-08
**Status**: Draft
**Input**: User description: REST API server using Swift Hummingbird, SQLite database, background job processing for transcript download and summarization

## Clarifications

### Session 2025-12-08

- Q: What is the exact command-line interface for `lemmeread-download-cli`? → A: Video ID as positional argument: `lemmeread-download-cli VIDEOID`
- Q: How should the API handle concurrent/duplicate submissions of the same video? → A: Return existing job ID if same video ID already queued/in-progress; only create new task if previous task completed or failed
- Q: What fields should the POST response include in the JSON body? → A: Full task object: `{ task_id, video_id, video_url, status, created_at, updated_at }`

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 - iOS User Submits Video for Summarization (Priority: P1)

The iOS app user wants to quickly submit a YouTube video URL for summarization without waiting for the result. The user provides a video URL in various formats and receives immediate confirmation that the job has been queued. The iOS app stores the job ID and can later check status.

**Why this priority**: This is the core user journey. iOS users rely on the REST API to offload processing to the backend, and immediate job queuing is essential for responsive UX. Without this, users cannot initiate work.

**Independent Test**: Can be fully tested by submitting a valid YouTube URL via POST `/api/v1/summarize`, receiving a job ID and success status, and verifying a database entry was created. Delivers core functionality: job submission workflow.

**Acceptance Scenarios**:

1. **Given** iOS app with valid YouTube URL, **When** user submits via POST `/api/v1/summarize`, **Then** API returns 202 Accepted with full task object (task_id, video_id, video_url, status="pending", timestamps) within 500ms
2. **Given** valid URLs in formats: `https://www.youtube.com/watch?v=VIDEOID`, `https://youtu.be/VIDEOID?si=...`, **When** submitted, **Then** API extracts video ID correctly and queues task
3. **Given** invalid URL (missing video ID or wrong format), **When** submitted, **Then** API returns 400 Bad Request with descriptive error message within 100ms
4. **Given** URL with query parameters or fragment identifiers, **When** submitted, **Then** API extracts core video ID correctly and ignores extraneous parameters
5. **Given** same video ID already in pending/downloading/summarizing state, **When** submitted again, **Then** API returns 202 Accepted with existing task_id and current status (not creating duplicate)

---

### User Story 2 - iOS User Monitors Job Status (Priority: P1)

The iOS app user wants to retrieve a list of all queued and in-progress jobs to see what's currently being processed. The list shows job IDs, statuses (pending, downloading, summarizing, completed, failed), video URLs, and timestamps.

**Why this priority**: P1 because users need visibility into queued jobs. Without a way to list jobs, users cannot track which videos are being processed or retry failed jobs.

**Independent Test**: Can be fully tested by querying GET `/api/v1/jobs`, verifying response contains all queued/in-progress tasks with correct fields, and validating response within 1 second for reasonable data volume. Delivers job tracking functionality independently.

**Acceptance Scenarios**:

1. **Given** multiple queued jobs in database, **When** user calls GET `/api/v1/jobs`, **Then** API returns JSON array of all jobs with status, timestamps, and video IDs
2. **Given** no jobs in system, **When** user calls GET `/api/v1/jobs`, **Then** API returns empty array with 200 OK
3. **Given** a mix of pending, downloading, summarizing, completed, and failed jobs, **When** user calls GET `/api/v1/jobs`, **Then** all statuses are represented in response

---

### User Story 3 - iOS User Retrieves Completed Transcripts (Priority: P2)

The iOS app user wants to list all downloaded and summarized transcripts. The user can view transcript details, timestamps, and associate them with the original video URL.

**Why this priority**: P2 because it's important for app functionality but less critical than job submission/monitoring. Users can still use the app without retrieving historical transcripts; they can always re-request summarization.

**Independent Test**: Can be fully tested by querying GET `/api/v1/transcripts`, verifying response contains all transcript records with video IDs, summaries, and timestamps. Delivers transcript retrieval independently.

**Acceptance Scenarios**:

1. **Given** completed summarization jobs with stored transcripts, **When** user calls GET `/api/v1/transcripts`, **Then** API returns JSON array of all transcripts with summaries, video IDs, and timestamps
2. **Given** no transcripts stored yet, **When** user calls GET `/api/v1/transcripts`, **Then** API returns empty array with 200 OK
3. **Given** transcripts from various videos, **When** user calls GET `/api/v1/transcripts`, **Then** each record is correctly associated with its video ID

---

### Edge Cases

- What happens when video URL is provided but video ID cannot be extracted (malformed URL, unsupported format)?
- How does system handle the case where lemmeread-download-cli subprocess times out or crashes during transcript download?
- What happens if lemmeread-summarize-cli fails due to unsupported file encoding or corrupted transcript data?
- How does system handle concurrent requests to submit the same video URL multiple times? **Clarified**: Return existing job ID if video is already queued/in-progress; create new task only if previous task completed/failed.
- What happens if database becomes unavailable during job status update?
- What happens if API receives a valid video ID but the YouTube video no longer exists or transcript is unavailable?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: API MUST accept POST requests to `/api/v1/summarize` with YouTube video URL in request body
- **FR-002**: API MUST extract video ID from YouTube URLs in the following formats:
  - `https://www.youtube.com/watch?v=VIDEOID`
  - `https://youtube.com/watch?v=VIDEOID`
  - `https://youtu.be/VIDEOID?si=TqLMNNHmYDdm4rWi`
  - `https://www.youtu.be/VIDEOID?si=TqLMNNHmYDdm4rWi`
  - `https://youtu.be/watch?v=VIDEOID`
  - `https://www.youtu.be/watch?v=VIDEOID`
  - `https://www.youtube.com/watch?v=VIDEOID&list=WL&index=4&pp=gAQBiAQB`
  - `https://youtube.com/watch?v=VIDEOID&list=WL&index=4&pp=gAQBiAQB`
- **FR-003**: API MUST validate video ID extraction before queuing task; return 400 Bad Request if extraction fails
- **FR-004**: API MUST return 202 Accepted immediately after queuing task (not wait for processing)
- **FR-005**: API MUST create database record in "queued_tasks" table with fields: task_id, video_url, video_id, status (initial value: "pending"), created_at, updated_at
- **FR-006**: API MUST spawn background job that executes the following sequence:
  1. Invoke `lemmeread-download-cli VIDEOID` to download transcript
  2. On success, update task status to "downloaded"
  3. Invoke `lemmeread-summarize-cli --file <transcript_file>` to summarize
  4. On success, store result in "transcripts" table with fields: transcript_id, task_id, video_id, raw_transcript, summary, created_at
  5. Update task status to "completed"
  6. On failure at any step, update task status to "failed" with error reason
- **FR-007**: API MUST expose GET `/api/v1/jobs` endpoint that returns all tasks from "queued_tasks" table as JSON array
- **FR-008**: API MUST expose GET `/api/v1/transcripts` endpoint that returns all completed transcripts from "transcripts" table as JSON array
- **FR-009**: API MUST update task status after every step in background job (pending → downloaded → summarizing → completed or failed)
- **FR-010**: API MUST use SQLite database for persistence of tasks and transcripts
- **FR-011**: API MUST be built with Swift Hummingbird framework
- **FR-012**: API MUST be runnable on macOS and Linux (no platform-specific code)
- **FR-013**: API response format MUST be JSON with consistent error schema including HTTP status, error code, and descriptive message
- **FR-014**: API MUST handle missing or malformed request bodies with 400 Bad Request response
- **FR-015**: API MUST detect duplicate video ID submissions: if the same video ID is already in a queued/downloading/summarizing state, return the existing task ID and status instead of creating a new task. Only create a new task if the previous task is in completed or failed state.
- **FR-016**: POST `/api/v1/summarize` success response (202 Accepted) MUST return full task object as JSON: `{ task_id (UUID), video_id (string), video_url (string), status (string), created_at (ISO 8601 timestamp), updated_at (ISO 8601 timestamp) }`

### Key Entities

- **Queued Task**: Represents a submitted job for transcript download and summarization. Attributes: task_id (UUID), video_url (string), video_id (string), status (enum: pending/downloading/summarizing/completed/failed), error_reason (optional string), created_at (timestamp), updated_at (timestamp)
- **Transcript**: Represents the result of successful transcript download and summarization. Attributes: transcript_id (UUID), task_id (UUID, foreign key), video_id (string), raw_transcript (text), summary (text), created_at (timestamp)

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: API responds to `/api/v1/summarize` within 500ms for all valid and invalid URLs (immediate queue confirmation without processing delay)
- **SC-002**: API correctly extracts video IDs from all 8 specified YouTube URL formats without errors
- **SC-003**: Background job correctly updates task status at each processing step (pending → downloading → summarizing → completed), with updates visible within 1 second of completion
- **SC-004**: Transcript download via `lemmeread-download-cli` subprocess completes within 30 seconds or fails gracefully with status update
- **SC-005**: Summarization via `lemmeread-summarize-cli` subprocess completes within 60 seconds or fails gracefully with status update
- **SC-006**: API handles 100 concurrent job submissions with no data loss or corruption
- **SC-007**: Jobs list endpoint (`GET /api/v1/jobs`) returns response within 2 seconds for up to 1000 queued jobs
- **SC-008**: Transcripts list endpoint (`GET /api/v1/transcripts`) returns response within 2 seconds for up to 10,000 stored transcripts
- **SC-009**: All API responses include appropriate HTTP status codes (202 for accepted jobs, 200 for successful retrieval, 400 for bad requests, 500 for server errors)
- **SC-010**: iOS client can successfully parse all API responses as valid JSON and display job status and transcript data to users

## Assumptions

- **Database**: SQLite is embedded in the REST API process; no separate database server required
- **CLI Availability**: Both `lemmeread-download-cli` and `lemmeread-summarize-cli` are available on the system PATH where API runs
- **File Handling**: Temporary transcript files are stored in a local directory accessible to the API process and cleaned up after summarization
- **Video ID Extraction**: Regular expressions or URL parsing library can reliably extract video IDs from specified URL formats
- **No Authentication (MVP)**: The API does not require authentication for initial implementation (as per constitution baseline)
- **Background Job Execution**: Swift concurrency or similar mechanism is used to run jobs without blocking HTTP request handling
- **Error Resilience**: If CLI subprocess fails, the API captures error output and stores error reason in database; job status becomes "failed"
