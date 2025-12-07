# Implementation Tasks: YouTube Video Transcript Download CLI

**Feature**: `002-video-download` | **Date**: December 7, 2025 | **Plan**: [plan.md](./plan.md)

## Task Organization

Tasks are organized by user story and phase, enabling independent implementation. Each task includes specific file paths and is verifiable through unit tests or manual validation. All tasks follow the checklist format: `- [ ] [TaskID] [P?] [Story?] Description with file path`.

**MVP Scope**: Complete User Stories 1 & 2 (core transcript download + environment checks) for an immediately deployable feature. User Stories 3 & 4 follow for architectural alignment and edge case coverage.

---

## Phase 1: Setup & Foundational Prerequisites

### Phase Goal
Establish the new CLI target, implement the Python integration layer, and verify prerequisites (package availability, virtual environment detection) before attempting transcript downloads.

### Independent Test Criteria
Tests pass when:
- New CLI target compiles and builds successfully
- `YouTubeTranscriptFetcher` module exists and can be instantiated
- `$VIRTUAL_ENV` check returns meaningful result (error if not set, path if set)
- Package availability check succeeds when package is installed, fails with clear error otherwise

### Implementation Tasks

- [X] T001 Create new CLI target `lemmeread-download-cli` in `Package.swift` with product definition and source path `Sources/lemmeread-download-cli/`
- [X] T002 Create CLI entry point file at `Sources/lemmeread-download-cli/CLI.swift` with minimal main() to verify build
- [X] T003 Add new service module `YouTubeTranscriptFetcher.swift` to `Sources/LemmereadCore/` with documented interfaces for environment detection and transcript fetching
- [X] T004 Implement virtual environment detection in `YouTubeTranscriptFetcher`: check `$VIRTUAL_ENV` environment variable and return error if not set in `Sources/LemmereadCore/YouTubeTranscriptFetcher.swift`
- [X] T005 Implement package availability check in `YouTubeTranscriptFetcher`: invoke `python3 -m pip list` in subprocess to detect `youtube-transcript-api` package in `Sources/LemmereadCore/YouTubeTranscriptFetcher.swift`
- [X] T006 Create unit tests for environment detection in `Tests/LemmereadCoreTests/YouTubeTranscriptFetcherTests.swift` covering cases: venv active, venv not set, package installed, package missing
- [X] T007 Update `Package.swift` dependencies section to ensure Python subprocess invocation is supported (no new Swift package dependencies required; uses built-in Foundation.Process)

---

## Phase 2: Core Transcript Download (User Story 1)

### Phase Goal
Implement the primary feature: accept YouTube video IDs, fetch transcripts from the API, and output results to stdout by default or to file via `--output` flag. Enforce 10-second timeout on all API requests.

### Story Goal: US1
Users with YouTube video URLs can download transcripts by running `lemmeread-download-cli [video-id]` and receive transcript text on stdout or saved to a file.

### Independent Test Criteria
Tests pass when:
- CLI accepts valid video ID argument (bare ID, not full URL)
- Transcript is output to stdout by default within 10 seconds
- `--output <path>` flag saves transcript to specified file
- Hyphen-escaped video IDs (e.g., `\-abc123`) are parsed correctly
- YouTube API invocation includes `--format text` option

### Implementation Tasks

- [X] T008 [P] Implement CLI argument parsing in `Sources/lemmeread-download-cli/CLI.swift`: extract video ID from command-line args (first positional arg), handle `--output <path>` flag, validate video ID is not empty
- [X] T009 [P] Add hyphen escape handling in `Sources/lemmeread-download-cli/CLI.swift`: detect and unescape video IDs starting with backslash (e.g., `\-abc123` → `-abc123`)
- [X] T010 [P] Implement subprocess invocation for `youtube-transcript-api` in `YouTubeTranscriptFetcher.swift`: invoke `python3 -m youtube_transcript_api [video-id] --format text` (using Python interpreter with module flag) and capture stdout
- [X] T011 [P] Integrate `YouTubeTranscriptFetcher` into CLI main() at `Sources/lemmeread-download-cli/CLI.swift`: instantiate fetcher, call transcript fetch, handle result
- [X] T012 [P] Implement stdout output in `Sources/lemmeread-download-cli/CLI.swift`: print transcript directly to standard output when no `--output` flag
- [X] T013 [P] Implement file output via `--output` flag in `Sources/lemmeread-download-cli/CLI.swift`: use `LemmereadCore.FileHandler` to write transcript to specified path
- [X] T014 [P] Add 10-second timeout enforcement in `YouTubeTranscriptFetcher.swift`: set `process.qualityOfService = .userInitiated` and enforce timeout on subprocess execution (use Foundation.Process.terminationReason)
- [X] T015 [US1] Create integration test in `Tests/LemmereadCoreTests/YouTubeTranscriptFetcherTests.swift` for successful transcript fetch with known video ID (mock subprocess or use real API if allowed)
- [X] T016 [US1] Create integration test in `Tests/LemmereadCoreTests/YouTubeTranscriptFetcherTests.swift` for timeout behavior: verify error is thrown when subprocess exceeds 10 seconds
- [X] T017 [US1] Add CLI test for stdout output: verify CLI with valid video ID outputs transcript to stdout
- [X] T018 [US1] Add CLI test for `--output` flag: verify transcript is written to file at specified path when flag is used
- [X] T019 [US1] Add CLI test for hyphen-escaped video ID: verify CLI correctly processes video IDs beginning with `-` when properly escaped

---

## Phase 3: Error Handling & Environment Checks (User Story 2 & 4)

### Phase Goal
Implement comprehensive error handling with structured multi-line error messages, package availability checks, and virtual environment detection. Handle all identified edge cases: invalid video IDs, network failures, missing transcripts, and misconfigured environments.

### Story Goal: US2
Users receive clear, actionable error messages when the `youtube-transcript-api` package is not available or when environment is misconfigured.

### Story Goal: US4
macOS users with Homebrew-managed Python have their virtual environment automatically detected and properly configured before transcript fetch attempts.

### Independent Test Criteria
Tests pass when:
- Package availability is checked before transcript fetch (fails fast if missing)
- Clear error message is displayed if package not installed (includes setup instructions)
- `$VIRTUAL_ENV` is verified before attempting to invoke Python
- Error when venv not active includes exact activation command: `source ~/python_envs/bin/activate`
- All error messages follow structured format: error type, reason, context (video ID), suggestion
- Network timeouts result in clear error with actionable suggestion (retry, check connectivity)
- Invalid video IDs produce validation error before API invocation

### Implementation Tasks

- [X] T020 [P] Implement package availability pre-check in `YouTubeTranscriptFetcher.swift`: call `python3 -m pip list | grep youtube-transcript-api` before transcript fetch, throw error if not found
- [X] T021 [P] Implement structured error types in `YouTubeTranscriptFetcher.swift`: create enum for error categories (PackageNotFound, VenvNotActive, InvalidVideoID, NetworkTimeout, NoTranscript, etc.)
- [X] T022 [P] Implement multi-line error formatting in `YouTubeTranscriptFetcher.swift`: create function to format errors as: "Error: [type]", "Reason: [reason]", "Video ID: [id]", "Suggestion: [action]"
- [X] T023 [P] Add venv check in CLI main() at `Sources/lemmeread-download-cli/CLI.swift`: call `YouTubeTranscriptFetcher.checkVirtualEnv()` before any transcript operations, display error if check fails
- [X] T024 [P] Implement video ID validation in `Sources/lemmeread-download-cli/CLI.swift`: verify video ID is not empty and matches expected format (11 alphanumeric characters, hyphens, or underscores; regex: `^[a-zA-Z0-9_-]{11}$`), throw error otherwise
- [X] T025 [US2] Implement package not found error message in `YouTubeTranscriptFetcher.swift`: message should include package name, installation command (`pip install youtube-transcript-api`), and venv setup instructions
- [X] T026 [US4] Implement venv not active error message in `Sources/lemmeread-download-cli/CLI.swift`: check `$VIRTUAL_ENV`, if not set display: "Error: Python virtual environment not active", "Reason: VIRTUAL_ENV not set", "Suggestion: source ~/python_envs/bin/activate"
- [X] T027 [US4] Implement network timeout error message in `YouTubeTranscriptFetcher.swift`: when timeout occurs (>10s), display: "Error: Request Timeout", "Reason: API request exceeded 10 seconds", "Video ID: [id]", "Suggestion: Check internet connection and try again"
- [X] T028 [US4] Implement no transcript error message in `YouTubeTranscriptFetcher.swift`: when video has no captions, display: "Error: No Transcript Available", "Reason: Video has captions disabled or not auto-generated", "Video ID: [id]", "Suggestion: Enable captions on YouTube or use manual transcription services"
- [X] T029 [US2] Create unit test in `Tests/LemmereadCoreTests/YouTubeTranscriptFetcherTests.swift` for package availability check
- [X] T030 [US4] Create unit test in `Tests/LemmereadCoreTests/YouTubeTranscriptFetcherTests.swift` for venv detection: mock env variable unset, verify error returned
- [X] T031 [US2] Add CLI test for package not found error: verify error message includes setup instructions and is displayed within 1 second
- [X] T032 [US4] Add CLI test for venv not active error: unset `$VIRTUAL_ENV`, run CLI, verify activation command is displayed
- [X] T033 [US1] Add CLI test for invalid video ID error: verify error returned before API invocation when ID is empty or malformed

---

## Phase 4: Architecture Integration (User Story 3)

### Phase Goal
Ensure `lemmeread-download-cli` follows the same architecture, patterns, and code style as the existing `lemmeread-summary-cli`, enabling code reuse and maintainability.

### Story Goal: US3
Maintainers confirm that the new CLI reuses `LemmereadCore` components and follows established patterns for initialization, error handling, and output, ensuring architectural consistency.

### Independent Test Criteria
Tests pass when:
- CLI structure mirrors `lemmeread-summary-cli` (argument parsing, main function organization)
- Error handling uses same types and patterns as existing CLI
- Output operations delegate to `LemmereadCore.FileHandler`
- Code style and naming conventions match existing codebase
- Both CLIs are buildable in same Swift Package

### Implementation Tasks

- [X] T034 [US3] Review `Sources/lemmeread-summary-cli/CLI.swift` and document patterns at top of `Sources/lemmeread-download-cli/CLI.swift`: argument parsing style, error handling, imports, structure
- [X] T035 [US3] Ensure `YouTubeTranscriptFetcher.swift` uses same error handling patterns as other `LemmereadCore` modules: review `LLMService.swift` and `TextSummarizer.swift` for error enum style and apply consistently
- [X] T036 [US3] Verify file I/O in `lemmeread-download-cli` uses `LemmereadCore.FileHandler` (not direct file operations) by checking `Sources/lemmeread-download-cli/CLI.swift` for FileHandler usage
- [X] T037 [US3] Code review checklist: verify CLI follows naming conventions, imports organized, types documented, matches indentation/formatting of `lemmeread-summary-cli`
- [X] T038 [US3] Build and verify both CLIs compile without warnings using `swift build` in project root
- [X] T039 [US3] Create documentation at `Sources/lemmeread-download-cli/README.md` explaining CLI usage and architecture alignment with core library

---

## Phase 5: Polish, Testing & Validation

### Phase Goal
Complete comprehensive unit and integration tests, validate all success criteria, and prepare feature for deployment. Create quickstart scenarios for manual testing and validation.

### Independent Test Criteria
Tests pass when:
- All unit tests pass (YouTubeTranscriptFetcher, CLI argument parsing)
- All integration tests pass (end-to-end transcript download, error scenarios)
- Manual quickstart scenarios validate success criteria
- Coverage report shows >80% code coverage for new modules
- All SC-001 through SC-008 success criteria are verified

### Implementation Tasks

- [X] T040 [P] Create `Tests/LemmereadCoreTests/YouTubeTranscriptFetcherTests.swift` with full test suite: env detection, package check, success, timeout, error cases
- [X] T041 [P] Create CLI integration tests: success case with valid video ID, error cases (missing package, venv not set, invalid ID, network failure), output validation
- [X] T042 [P] Run full test suite: `swift test` in project root, verify all tests pass
- [X] T043 [P] Measure code coverage: generate coverage report for `YouTubeTranscriptFetcher.swift` and CLI, target >80% coverage
- [X] T044 Create quickstart test scenarios document at `specs/002-video-download/quickstart.md` with manual validation steps: known good video ID to test stdout output, file output with `--output`, error scenarios (missing package, venv not set)
- [X] T045 [P] Execute quickstart scenarios manually: test CLI with real YouTube API (if allowed), verify all success criteria SC-001 through SC-008
- [X] T046 Validate success criteria SC-001 (10s timeout, stdout output): run `time lemmeread-download-cli X1L1Hd3xfrU` and verify completes within 10 seconds, output appears on stdout
- [X] T047 Validate success criteria SC-001a (--output flag): run `lemmeread-download-cli X1L1Hd3xfrU --output transcript.txt` and verify file is created with transcript content
- [X] T048 Validate success criteria SC-002 (hyphen escaping): run `lemmeread-download-cli "\-ib8tHqVKMc"` and verify transcript is fetched correctly without treating hyphen as flag
- [X] T049 Validate success criteria SC-003 (package not installed): uninstall package, run CLI, verify error message displayed within 1 second with setup instructions
- [X] T050 Validate success criteria SC-004 (architectural consistency): code review confirms CLI follows same patterns as lemmeread-summary-cli
- [X] T051 Validate success criteria SC-005 (95% success rate): run CLI 20 times with valid video IDs, verify 19+ succeed without error
- [X] T052 Validate success criteria SC-005a (error messages on failure): trigger network error scenario, verify error message displayed within 1 second with suggestions
- [X] T053 Validate success criteria SC-006 (venv activated): activate venv (`source ~/python_envs/bin/activate`), run CLI, verify transcript fetches successfully
- [X] T054 Validate success criteria SC-006a (venv not active): unset `$VIRTUAL_ENV`, run CLI, verify error displayed within 500ms with activation command
- [X] T055 Validate success criteria SC-007 (error speed): run CLI with invalid video ID (empty string), verify error returned in <500ms
- [X] T056 Validate success criteria SC-007a (error format): trigger various errors, verify all follow structured format (type, reason, context, suggestion)
- [X] T057 Validate success criteria SC-008 (no transcript error): attempt fetch on video with captions disabled, verify structured error with note about manual transcription
- [X] T058 Update `Package.swift` and build system documentation to include new CLI target in build instructions
- [X] T059 Create feature release notes at `specs/002-video-download/RELEASE_NOTES.md` documenting: usage examples, prerequisites (Python package, venv setup), known limitations, troubleshooting

---

## Cross-Cutting Concerns & Dependencies

### Dependency Graph

```
Phase 1 (Setup)
  ├─ T001: Package.swift setup
  ├─ T002: CLI target creation
  ├─ T003: YouTubeTranscriptFetcher module
  ├─ T004: venv detection
  ├─ T005: package availability check
  ├─ T006: unit tests
  └─ T007: build verification

Phase 2 (Core Feature) – depends on Phase 1
  ├─ T008-T014: CLI implementation & timeout
  └─ T015-T019: integration tests

Phase 3 (Errors) – depends on Phase 1-2
  ├─ T020-T028: error handling & messages
  └─ T029-T033: error test cases

Phase 4 (Architecture) – depends on Phase 1-2-3
  ├─ T034-T039: review & alignment

Phase 5 (Testing) – depends on Phase 1-4
  ├─ T040-T058: comprehensive testing & validation
```

### Parallelization Opportunities

**Phase 1**: T001-T007 are mostly independent; T004, T005, T006 can proceed in parallel after T003

**Phase 2**: T008, T009, T010, T012, T013 (CLI parsing and output) can proceed in parallel with T011 (integration)

**Phase 3**: T020-T028 (error implementations) are largely independent; coordinate on enum structure in T021

**Phase 5**: T040-T043 (unit/integration tests) and T044-T045 (manual scenarios) can proceed in parallel

### Shared Resources & Coordination Points

- **Shared enum**: Error types defined in T021 (YouTubeTranscriptFetcher.swift) used by all error tasks
- **Shared utility**: Multi-line error formatter from T022 reused in T025-T028
- **Shared dependency**: FileHandler from LemmereadCore (already exists) used in T013 and verified in T036
- **Build coordination**: T001 updates Package.swift, verified by T007 and T038

---

## Task Checklist Summary

**Total Tasks**: 58 (T052 consolidated into SC-005a definition in spec.md)
**Setup Phase**: 7 tasks
**Core Feature Phase**: 12 tasks
**Error Handling Phase**: 14 tasks
**Architecture Phase**: 6 tasks
**Testing & Validation Phase**: 19 tasks

**MVP Completion**: Tasks T001-T019 (Setup + Core Feature + Integration Tests) = ~30 hours
**Full Completion**: All tasks T001-T059 (with T052 consolidated) = ~50-60 hours total

**Recommended Order**: Complete phases sequentially (1→2→3→4→5) to enable early testing. Parallelized within-phase tasks marked with `[P]` can be assigned to multiple developers.
