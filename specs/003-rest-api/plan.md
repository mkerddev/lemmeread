# Implementation Plan: REST API for iOS Client

**Branch**: `003-rest-api` | **Date**: 2025-12-08 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/003-rest-api/spec.md`

## Summary

Build a lightweight REST API server using Swift Hummingbird that serves as a backend for the iOS app. The API accepts YouTube video URLs, extracts video IDs, and orchestrates background jobs to download transcripts and summarize them using existing CLI tools. The API provides endpoints to submit jobs, monitor status, and retrieve completed transcripts. All data is persisted in SQLite. The API is platform-agnostic (runs on macOS and Linux) and integrates with the existing `lemmeread-download-cli` and `lemmeread-summary-cli` tools.

## Technical Context

**Language/Version**: Swift 6.0+

**Primary Dependencies**:
- Swift Hummingbird (HTTP server framework)
- SQLite (embedded database via GRDB or similar)
- Swift Testing framework (unit testing)
- Foundation (URL parsing, Process API for subprocess invocation)

**Storage**: SQLite with two main tables:
- `queued_tasks`: Job submission records with status tracking
- `transcripts`: Downloaded and summarized content

**Testing**: Swift Testing framework for unit and integration tests; mock protocols for CLI subprocess invocation

**Target Platform**: macOS 14.0+ and Linux (Debian/Ubuntu compatible)

**Performance Goals**:
- POST `/api/v1/summarize` responds within 500ms (immediate queue confirmation)
- GET endpoints respond within 2 seconds for up to 1000-10000 records
- Concurrent handling of 100+ simultaneous job submissions
- Background job timeout: 30s for download, 60s for summarization

**Constraints**:
- SQLite embedded in API process (no external database)
- Both CLIs must be available on system PATH
- Temporary transcript files cleaned up after processing
- No external LLM calls from API (macOS uses FoundationModels; iOS delegates to API)

**Scale/Scope**:
- Initial MVP: single-machine deployment
- Concurrent jobs: 100+
- Job queue: up to 1000 in-flight tasks
- Transcript storage: up to 10000 records

## Constitution Check

**Compliance**: ✅ Full compliance with lemmeread Monorepo Constitution v2.0.0

- ✅ **Principle I (Local-First)**: API respects local-only processing; only approved external API is YouTube transcript download
- ✅ **Principle II (Multi-Project Separation)**: REST API is thin wrapper around LemmereadCore logic; no platform-specific code; iOS app accesses only via HTTP
- ✅ **Principle III (Unit Tests)**: Business logic tested; CLI subprocess calls mocked in tests; integration tests validate subprocess invocation
- ✅ **Principle IV (Protocol-Based Abstraction)**: CLI subprocess interaction abstracted as protocol for testability
- ✅ **Principle V (Single Responsibility)**: API handles HTTP contract, request validation, response formatting; core logic remains in LemmereadCore

## Project Structure

### Documentation (this feature)

```text
specs/003-rest-api/
├── plan.md                  # This file
├── spec.md                  # Feature specification
├── data-model.md            # Database schema and relationships
├── contracts/
│   ├── post-summarize.md    # POST /api/v1/summarize contract
│   ├── get-jobs.md          # GET /api/v1/jobs contract
│   └── get-transcripts.md   # GET /api/v1/transcripts contract
├── research.md              # Swift Hummingbird patterns, subprocess handling
└── tasks.md                 # Generated task breakdown by user story
```

### Source Code (repository root)

```text
Sources/
├── LemmereadCore/           # Existing shared library (no changes needed for MVP)
├── lemmeread-download-cli/  # Existing CLI (invoked as subprocess)
├── lemmeread-summary-cli/   # Existing CLI (invoked as subprocess)
└── lemmeread-rest-api/      # NEW: REST API server
    ├── main.swift
    ├── Models/
    │   ├── QueuedTask.swift
    │   ├── Transcript.swift
    │   └── APIResponse.swift
    ├── Handlers/
    │   ├── SummarizeHandler.swift
    │   ├── JobsHandler.swift
    │   └── TranscriptsHandler.swift
    ├── Services/
    │   ├── DatabaseService.swift
    │   ├── CLIService.swift (subprocess protocol)
    │   └── VideoIDExtractor.swift
    └── Middleware/
        └── ErrorHandling.swift

Tests/
└── lemmeread-rest-api/
    ├── SummarizeHandlerTests.swift
    ├── JobsHandlerTests.swift
    ├── TranscriptsHandlerTests.swift
    ├── DatabaseServiceTests.swift
    ├── VideoIDExtractorTests.swift
    └── CLIServiceTests.swift (mocked subprocess)
```

## Architecture Overview

### High-Level Flow

```
iOS App (HTTP Client)
    ↓
POST /api/v1/summarize (YouTube URL)
    ↓ (extract video ID, validate)
[REST API Server - Hummingbird]
    ↓ (create DB record, spawn background job)
Background Job Queue
    ├─ Download: invoke lemmeread-download-cli VIDEOID
    ├─ Summarize: invoke lemmeread-summarize-cli --file <transcript>
    └─ Update Status: pending → downloaded → summarizing → completed
    ↓
GET /api/v1/jobs (retrieve job list)
GET /api/v1/transcripts (retrieve completed results)
    ↓
Response JSON to iOS App
```

### Database Schema

**Table: queued_tasks**
- `task_id` (UUID, primary key)
- `video_url` (TEXT, not null)
- `video_id` (TEXT, not null, unique-when-pending/downloading/summarizing)
- `status` (TEXT: pending, downloading, summarizing, completed, failed)
- `error_reason` (TEXT, optional)
- `created_at` (TIMESTAMP, default now)
- `updated_at` (TIMESTAMP, updated after each status change)

**Table: transcripts**
- `transcript_id` (UUID, primary key)
- `task_id` (UUID, foreign key → queued_tasks)
- `video_id` (TEXT)
- `raw_transcript` (TEXT)
- `summary` (TEXT)
- `created_at` (TIMESTAMP)

### Key Components

1. **VideoIDExtractor**: Parses 8 YouTube URL formats and extracts video ID. Reusable as protocol for testability.
2. **DatabaseService**: Manages SQLite schema, migrations, CRUD operations for tasks and transcripts.
3. **CLIService**: Abstraction for subprocess invocation (lemmeread-download-cli, lemmeread-summarize-cli). Mockable for testing.
4. **SummarizeHandler**: HTTP POST handler for `/api/v1/summarize`. Validates input, extracts video ID, detects duplicates, creates DB record, spawns background job.
5. **JobsHandler**: HTTP GET handler for `/api/v1/jobs`. Returns all queued tasks as JSON array.
6. **TranscriptsHandler**: HTTP GET handler for `/api/v1/transcripts`. Returns all completed transcripts as JSON array.
7. **Background Job Orchestrator**: Swift async/await based task runner. Updates task status after each CLI invocation.

## Phased Delivery

### Phase 1: Foundation (Week 1)
- [x] Specification complete and clarified
- [ ] Create project structure and package configuration
- [ ] Implement database schema and SQLite integration
- [ ] Implement VideoIDExtractor with unit tests for all 8 URL formats
- [ ] Set up Hummingbird HTTP server skeleton

### Phase 2: Core API Endpoints (Week 2)
- [ ] Implement POST `/api/v1/summarize` endpoint with duplicate detection
- [ ] Implement GET `/api/v1/jobs` endpoint
- [ ] Implement GET `/api/v1/transcripts` endpoint
- [ ] Implement error handling and consistent JSON response schema
- [ ] Integration tests for all endpoints

### Phase 3: Background Job Processing (Week 2-3)
- [ ] Implement CLIService abstraction for subprocess invocation
- [ ] Implement background job orchestrator (async task runner)
- [ ] Implement status update lifecycle (pending → downloading → summarizing → completed/failed)
- [ ] Implement file cleanup for temporary transcripts
- [ ] Error handling for CLI subprocess timeouts and failures
- [ ] Integration tests for background job processing

### Phase 4: Testing & Hardening (Week 3)
- [ ] Unit tests for all services and handlers (target: >80% coverage for business logic)
- [ ] Concurrency testing (100+ simultaneous submissions)
- [ ] Subprocess timeout and failure scenarios
- [ ] Database transaction consistency
- [ ] Performance profiling and optimization

### Phase 5: Documentation & Polish (Week 4)
- [ ] API contract documentation (OpenAPI/Swagger)
- [ ] Deployment guide (macOS and Linux)
- [ ] Troubleshooting guide for CLI integration
- [ ] README updates for monorepo
- [ ] Code review and final polish

## Dependencies

### External (Required)

- **Swift Hummingbird**: HTTP server framework (latest stable)
- **GRDB**: SQLite wrapper for Swift (or equivalent)
- **Foundation**: Built-in (URL parsing, Process API)

### Internal

- **LemmereadCore**: No direct dependency for MVP; future consolidation possible
- **lemmeread-download-cli**: Invoked as subprocess (must be on PATH)
- **lemmeread-summary-cli**: Invoked as subprocess (must be on PATH)

### Testing

- **Swift Testing**: Built-in testing framework

## Known Risks & Mitigations

| Risk | Mitigation |
|------|-----------|
| CLI subprocess hangs or crashes | Implement 30s/60s timeouts; capture stderr; update status to "failed" with error reason |
| Database lock during concurrent submissions | Use SQLite transactions; implement row-level locking for duplicate detection |
| Temp file cleanup failure | Track generated temp files; implement cleanup on process shutdown |
| Video ID extraction fails for uncommon URL formats | Validate against all 8 specified formats; return 400 Bad Request if extraction fails |
| Background job queue grows unbounded | Monitor queue size; implement retention policy in future (defer to v2.0) |
| iOS client can't parse response JSON | Define schema in FR-016; integration test with actual iOS client |

## Success Metrics

- ✅ POST `/api/v1/summarize` responds within 500ms for all requests
- ✅ API correctly extracts video IDs from all 8 YouTube URL formats
- ✅ Duplicate submissions return existing job ID instead of creating new task
- ✅ Background jobs transition through all status states correctly
- ✅ API handles 100+ concurrent submissions without data loss
- ✅ GET endpoints respond within 2 seconds for 1000+ records
- ✅ All tests pass; >80% business logic coverage
- ✅ API runs successfully on both macOS and Linux

## Next Steps

1. **Data Model Phase**: Create `data-model.md` with detailed schema, migrations, and entity relationships
2. **Contracts Phase**: Create API contract documents for each endpoint (request/response schemas, status codes)
3. **Research Phase**: Document Swift Hummingbird patterns, subprocess handling, async/await patterns
4. **Tasks Phase**: Generate detailed task breakdown by user story and component
5. **Implementation**: Execute tasks in priority order per phased delivery schedule
