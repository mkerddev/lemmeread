---
description: "Task list for REST API feature implementation"
---

# Tasks: REST API for iOS Client

**Input**: Design documents from `/specs/003-rest-api/` (spec.md, plan.md)
**Status**: Ready for implementation
**Organization**: Tasks grouped by user story (P1, P1, P2) with foundational phase first

## Format: `[ID] [P?] [Story?] Description with file path`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story (US1, US2, US3)
- Include exact file paths in descriptions

## Phase 1: Setup & Foundation (Shared Infrastructure)

**Purpose**: Project initialization, database schema, and reusable components

### Setup & Package Configuration

- [ ] T001 Create Hummingbird project structure in `Sources/lemmeread-rest-api/` with Package.swift configuration
- [ ] T002 [P] Add Swift Hummingbird and GRDB dependencies to Package.swift for SQLite support
- [ ] T003 [P] Create main.swift entry point in `Sources/lemmeread-rest-api/main.swift` with basic Hummingbird server initialization

### Database & Schema Foundation

- [ ] T004 Create database schema migration in `Sources/lemmeread-rest-api/Database/schema.sql` with `queued_tasks` and `transcripts` tables
- [ ] T005 [P] Implement `DatabaseService.swift` in `Sources/lemmeread-rest-api/Services/DatabaseService.swift` with GRDB integration for CRUD operations
- [ ] T006 [P] Create `Migrations.swift` in `Sources/lemmeread-rest-api/Database/Migrations.swift` to manage schema versioning

### Data Models

- [ ] T007 Implement `QueuedTask.swift` in `Sources/lemmeread-rest-api/Models/QueuedTask.swift` as Codable struct for HTTP responses
- [ ] T008 [P] Implement `Transcript.swift` in `Sources/lemmeread-rest-api/Models/Transcript.swift` as Codable struct
- [ ] T009 [P] Implement `APIResponse.swift` in `Sources/lemmeread-rest-api/Models/APIResponse.swift` for consistent error and success response schema

### Core Services

- [ ] T010 Implement `VideoIDExtractor.swift` in `Sources/lemmeread-rest-api/Services/VideoIDExtractor.swift` with regex/URL parsing for all 8 YouTube URL formats
- [ ] T011 [P] Implement `CLIService.swift` protocol in `Sources/lemmeread-rest-api/Services/CLIService.swift` for subprocess abstraction (download and summarize commands)
- [ ] T012 [P] Implement `CLIServiceImpl.swift` in `Sources/lemmeread-rest-api/Services/CLIServiceImpl.swift` to invoke lemmeread-download-cli and lemmeread-summarize-cli with Process API

### Unit Tests for Foundation Components

- [ ] T013 Create test file `Tests/lemmeread-rest-api/VideoIDExtractorTests.swift` with tests for all 8 YouTube URL formats
- [ ] T014 [P] Create test file `Tests/lemmeread-rest-api/DatabaseServiceTests.swift` with CRUD operation tests (mock GRDB if needed)
- [ ] T015 [P] Create test file `Tests/lemmeread-rest-api/CLIServiceTests.swift` with mocked subprocess calls

---

## Phase 2: User Story 1 - iOS User Submits Video for Summarization (Priority: P1)

**Goal**: Implement POST `/api/v1/summarize` endpoint that accepts YouTube URLs, extracts video IDs, detects duplicates, creates database records, and spawns background jobs

**Independent Test**: Submit valid YouTube URL via POST, receive 202 Accepted with full task object, verify database entry created

### Endpoint Implementation

- [ ] T016 [US1] Implement `SummarizeHandler.swift` in `Sources/lemmeread-rest-api/Handlers/SummarizeHandler.swift` to handle POST `/api/v1/summarize` requests
- [ ] T017 [US1] [P] Implement request body parsing and video URL validation in SummarizeHandler
- [ ] T018 [US1] [P] Implement video ID extraction and duplicate detection logic (FR-015: return existing task_id if queued/in-progress)
- [ ] T019 [US1] [P] Implement database record creation for new tasks in `queued_tasks` table with status="pending"
- [ ] T020 [US1] [P] Implement 202 Accepted response with full task object (task_id, video_id, video_url, status, created_at, updated_at) per FR-016
- [ ] T021 [US1] [P] Implement error handling for malformed URLs and return 400 Bad Request with descriptive error message (target: <100ms)

### Background Job Orchestration

- [ ] T022 [US1] Implement `BackgroundJobOrchestrator.swift` in `Sources/lemmeread-rest-api/Services/BackgroundJobOrchestrator.swift` to manage async job execution
- [ ] T023 [US1] [P] Implement status transition logic in BackgroundJobOrchestrator: pending → downloading → summarizing → completed/failed
- [ ] T024 [US1] [P] Implement subprocess invocation for transcript download: call CLIService.downloadTranscript(videoID) with 30-second timeout
- [ ] T025 [US1] [P] Implement database status update after download completion
- [ ] T026 [US1] [P] Implement subprocess invocation for summarization: call CLIService.summarizeTranscript(filePath) with 60-second timeout
- [ ] T027 [US1] [P] Implement transcript storage in `transcripts` table with raw_transcript and summary fields
- [ ] T028 [US1] [P] Implement error handling for subprocess timeouts and failures; update task status to "failed" with error_reason

### User Story 1 Tests

- [ ] T029 [US1] Create `Tests/lemmeread-rest-api/SummarizeHandlerTests.swift` with test for valid URL submission (202 Accepted response)
- [ ] T030 [US1] [P] Add test for invalid URL submission (400 Bad Request response)
- [ ] T031 [US1] [P] Add test for duplicate video ID submission (return existing task_id)
- [ ] T032 [US1] [P] Add test for URL with query parameters and fragment identifiers (correct video ID extraction)
- [ ] T033 [US1] [P] Add integration test for complete background job flow (download → summarize → store → update status)
- [ ] T034 [US1] [P] Add test for CLI subprocess timeout and failure handling

---

## Phase 3: User Story 2 - iOS User Monitors Job Status (Priority: P1)

**Goal**: Implement GET `/api/v1/jobs` endpoint that returns all queued/in-progress tasks with status, timestamps, and video IDs

**Independent Test**: Query GET `/api/v1/jobs`, verify response contains all queued tasks with correct fields, response within 1 second

### Endpoint Implementation

- [ ] T035 [US2] Implement `JobsHandler.swift` in `Sources/lemmeread-rest-api/Handlers/JobsHandler.swift` to handle GET `/api/v1/jobs` requests
- [ ] T036 [US2] [P] Implement database query to retrieve all tasks from `queued_tasks` table
- [ ] T037 [US2] [P] Implement JSON serialization of task objects with all fields (task_id, video_id, video_url, status, created_at, updated_at)
- [ ] T038 [US2] [P] Implement 200 OK response with array of task objects
- [ ] T039 [US2] [P] Implement empty array response when no jobs exist (200 OK)
- [ ] T040 [US2] [P] Implement performance optimization for large job queues (target: <2 seconds for 1000 records)

### User Story 2 Tests

- [ ] T041 [US2] Create `Tests/lemmeread-rest-api/JobsHandlerTests.swift` with test for retrieving multiple queued jobs (200 OK with JSON array)
- [ ] T042 [US2] [P] Add test for empty job list response
- [ ] T043 [US2] [P] Add test for response includes all job statuses (pending, downloading, summarizing, completed, failed)
- [ ] T044 [US2] [P] Add performance test to verify response time under 2 seconds for 1000+ records

---

## Phase 4: User Story 3 - iOS User Retrieves Completed Transcripts (Priority: P2)

**Goal**: Implement GET `/api/v1/transcripts` endpoint that returns all completed transcripts with video IDs, summaries, and timestamps

**Independent Test**: Query GET `/api/v1/transcripts`, verify response contains all transcript records with correct fields

### Endpoint Implementation

- [ ] T045 [US3] Implement `TranscriptsHandler.swift` in `Sources/lemmeread-rest-api/Handlers/TranscriptsHandler.swift` to handle GET `/api/v1/transcripts` requests
- [ ] T046 [US3] [P] Implement database query to retrieve all transcripts from `transcripts` table
- [ ] T047 [US3] [P] Implement JSON serialization of transcript objects with all fields (transcript_id, task_id, video_id, raw_transcript, summary, created_at)
- [ ] T048 [US3] [P] Implement 200 OK response with array of transcript objects
- [ ] T049 [US3] [P] Implement empty array response when no transcripts exist (200 OK)
- [ ] T050 [US3] [P] Implement performance optimization for large transcript collections (target: <2 seconds for 10000 records)

### User Story 3 Tests

- [ ] T051 [US3] Create `Tests/lemmeread-rest-api/TranscriptsHandlerTests.swift` with test for retrieving multiple transcripts (200 OK with JSON array)
- [ ] T052 [US3] [P] Add test for empty transcript list response
- [ ] T053 [US3] [P] Add test for correct association of transcripts with video IDs
- [ ] T054 [US3] [P] Add performance test to verify response time under 2 seconds for 10000+ records

---

## Phase 5: Error Handling & API Contract

**Purpose**: Implement consistent error handling across all endpoints and define API contract

### Error Handling & Middleware

- [ ] T055 [P] Implement `ErrorHandling.swift` middleware in `Sources/lemmeread-rest-api/Middleware/ErrorHandling.swift` for consistent error responses
- [ ] T056 [P] Implement HTTP status code mapping (202 for accepted jobs, 200 for success, 400 for bad requests, 500 for server errors)
- [ ] T057 [P] Implement JSON error response schema with error code and descriptive message
- [ ] T058 [P] Add global error handling to main.swift for unhandled exceptions

### API Contract Documentation

- [ ] T059 Create `specs/003-rest-api/contracts/post-summarize.md` documenting POST `/api/v1/summarize` with request/response schemas, status codes, error cases
- [ ] T060 [P] Create `specs/003-rest-api/contracts/get-jobs.md` documenting GET `/api/v1/jobs` with response schema, status codes
- [ ] T061 [P] Create `specs/003-rest-api/contracts/get-transcripts.md` documenting GET `/api/v1/transcripts` with response schema, status codes

### Integration & System Tests

- [ ] T062 Create `Tests/lemmeread-rest-api/IntegrationTests.swift` for end-to-end flow: submit job → monitor status → retrieve transcript
- [ ] T063 [P] Add concurrency test to verify handling of 100+ simultaneous submissions without data loss
- [ ] T064 [P] Add database transaction consistency tests
- [ ] T065 [P] Add subprocess failure and timeout recovery tests

---

## Phase 6: Documentation, Deployment & Polish

**Purpose**: Finalize documentation, deployment guides, and code quality

### Documentation

- [ ] T066 Create `specs/003-rest-api/data-model.md` with SQLite schema, migrations, entity relationships, and query patterns
- [ ] T067 [P] Create `specs/003-rest-api/research.md` documenting Swift Hummingbird patterns, subprocess handling, async/await patterns, GRDB usage
- [ ] T068 [P] Create deployment guide in `specs/003-rest-api/DEPLOYMENT.md` for macOS and Linux setup, CLI dependency verification, SQLite file location
- [ ] T069 [P] Create troubleshooting guide in `specs/003-rest-api/TROUBLESHOOTING.md` for common issues (CLI not found, subprocess timeout, database lock)
- [ ] T070 [P] Update `README.md` to introduce REST API and monorepo structure (cross-reference existing 001-text-summarization and 002-video-download features)

### Code Quality & Testing

- [ ] T071 Verify test coverage: >80% for business logic in services, handlers, and models
- [ ] T072 [P] Run linter and code formatter (swiftlint if available) across all source files
- [ ] T073 [P] Performance profiling: verify response times meet targets (500ms for POST, 2s for GET)
- [ ] T074 [P] Security review: validate input sanitization, subprocess argument escaping, database query parameterization

### Final Polish

- [ ] T075 Code review: have team review all implementation against spec and constitution
- [ ] T076 [P] Verify all tests pass: `swift test` on both macOS and Linux
- [ ] T077 [P] Manual testing: test all endpoints with curl/Postman against running API
- [ ] T078 [P] Verify iOS app can successfully connect, submit jobs, and retrieve results
- [ ] T079 [P] Update CHANGELOG.md with feature summary and version bump
- [ ] T080 [P] Branch merge: create PR to main with comprehensive summary

---

## Dependency Graph: User Story Completion Order

```
Phase 1: Foundation (All phases depend on this)
    ↓
Phase 2: User Story 1 - Submit Video (Core requirement; phase 3 & 4 depend on this)
    ├─→ Phase 3: User Story 2 - Monitor Status (Independent; requires T016-T021 from US1)
    └─→ Phase 4: User Story 3 - Retrieve Transcripts (Independent; requires T016-T021 from US1)
    ↓
Phase 5: Error Handling & API Contract (Refines all endpoints)
    ↓
Phase 6: Documentation & Polish (Final cleanup)
```

## Parallel Execution Examples

### Day 1-2: Foundation Tasks (Can run in parallel)
- **Stream A**: T001-T003 (Project setup) + T004-T006 (Database) → Can overlap
- **Stream B**: T007-T009 (Models) → Can start once schema decided
- **Stream C**: T010-T012 (Services) → Can start immediately
- **Stream D**: T013-T015 (Tests) → Can write while others build

### Day 3-4: User Story 1 Implementation (Can run in parallel)
- **Stream A**: T016-T021 (Endpoint handler)
- **Stream B**: T022-T028 (Background orchestration)
- **Stream C**: T029-T034 (Tests for both A & B)
→ All streams can overlap; coordinate on shared models and database access

### Day 5-6: User Stories 2 & 3 (Fully parallel)
- **Stream A**: T035-T044 (US2 endpoint + tests)
- **Stream B**: T045-T054 (US3 endpoint + tests)
→ Completely independent; both can run simultaneously

### Day 7: Integration & Polish
- **Stream A**: T055-T065 (Error handling + integration tests)
- **Stream B**: T066-T074 (Documentation + quality)
- **Stream C**: T075-T080 (Code review + merge)
→ Streams A & B can overlap; C depends on A & B

## Success Criteria Mapping

| Success Criterion | Task(s) |
|-------------------|---------|
| POST responds within 500ms | T016-T021, T033 |
| Extract video IDs from 8 URL formats | T010, T013 |
| Return existing job ID for duplicates | T018, T031 |
| Status transitions visible within 1s | T023-T028 |
| Download timeout 30s, summarize 60s | T024, T026, T034 |
| Handle 100+ concurrent submissions | T063 |
| Jobs list <2s for 1000 records | T040, T044 |
| Transcripts list <2s for 10k records | T050, T054 |
| HTTP status codes correct | T055-T057 |
| iOS client parses JSON responses | T078 |

## Task Count Summary

| Phase | Count | Stories |
|-------|-------|---------|
| Phase 1: Foundation | 15 | — |
| Phase 2: User Story 1 | 19 | US1 |
| Phase 3: User Story 2 | 10 | US2 |
| Phase 4: User Story 3 | 10 | US3 |
| Phase 5: Error Handling & Contract | 9 | — |
| Phase 6: Documentation & Polish | 15 | — |
| **TOTAL** | **78** | 3 |

**Estimated Effort**: 2-3 weeks (4 developers in parallel, or 1 developer sequentially)
