# Implementation Plan: YouTube Video Transcript Download CLI

**Branch**: `002-video-download` | **Date**: December 7, 2025 | **Spec**: [spec.md](./spec.md)

## Summary

This feature introduces a new Swift CLI called `lemmeread-download-cli` that downloads YouTube video transcripts using the `youtube-transcript-api` Python package. The CLI accepts a YouTube video ID, invokes the Python package with proper environment handling (virtual environment detection via `$VIRTUAL_ENV`), and outputs transcripts to stdout by default or to a file via `--output` flag. All network requests enforce a 10-second timeout with structured error messaging for failures.

The implementation reuses the existing `LemmereadCore` library for file handling, error management, and output formatting, maintaining architectural consistency with `lemmeread-summary-cli`. The CLI includes pre-flight checks for package availability and graceful failure modes for unavailable transcripts or misconfigured environments.

## Technical Context

**Language/Version**: Swift 5.9 (matches existing `lemmeread-summary-cli`)
**Primary Dependencies**: `youtube-transcript-api` (Python package), `LemmereadCore` (Swift)
**Storage**: Filesystem (transcript files written to disk when `--output` specified)
**Testing**: Swift XCTest (unit/integration); Python validation for `youtube-transcript-api` invocation
**Target Platform**: macOS (Homebrew Python environment)
**Project Type**: Multi-CLI Swift application (single repository, two executables)
**Performance Goals**: <10 seconds for transcript download from YouTube API
**Constraints**: 10-second timeout on API requests; macOS Python venv must be pre-activated
**Scale/Scope**: Single CLI tool; supports any publicly available YouTube video with captions

## Constitution Check

✅ **GATE PASSED** – No violations detected.

- Single repository containing both `lemmeread-summary-cli` and new `lemmeread-download-cli` ✓
- Shared `LemmereadCore` library (no duplication) ✓
- Clear separation of concerns: CLI argument parsing, Python invocation, error handling ✓
- Reuse existing error handling patterns from `lemmeread-summary-cli` ✓

## Project Structure

### Documentation (this feature)

```text
specs/002-video-download/
├── plan.md              # This file
├── spec.md              # Specification (input to this plan)
├── data-model.md        # Entity definitions (generated from spec)
├── contracts/           # (Not applicable - no API contracts)
├── research.md          # Technical decisions and rationale
├── quickstart.md        # Test scenarios and manual verification
└── checklists/
    └── requirements.md  # Specification quality checklist
```

### Source Code (repository root)

```text
Sources/
├── lemmeread-summary-cli/
│   └── CLI.swift         # Existing summary CLI (unchanged)
├── lemmeread-download-cli/
│   └── CLI.swift         # NEW: Download CLI entry point
├── LemmereadCore/
│   ├── CoreLogic.swift
│   ├── FileHandler.swift
│   ├── LLMService.swift
│   ├── TextSummarizer.swift
│   └── YouTubeTranscriptFetcher.swift  # NEW: YouTube integration
└── (other core modules)

Tests/
├── LemmereadCoreTests/
│   ├── YouTubeTranscriptFetcherTests.swift  # NEW
│   └── (existing tests unchanged)
└── (other test suites)

Package.swift  # Update dependencies as needed
```

**Structure Decision**: Extend existing single-repository Swift project by adding:
1. New CLI executable at `Sources/lemmeread-download-cli/CLI.swift`
2. New service module `YouTubeTranscriptFetcher.swift` in `LemmereadCore` to encapsulate Python invocation and error handling
3. Unit tests for the new fetcher module
4. Reuse existing `FileHandler` and error handling patterns

## Implementation Strategy

### Phase 1: Foundational Setup (Blocking Prerequisites)
- Create new CLI target in `Package.swift` and verify build
- Implement `YouTubeTranscriptFetcher` service module (Python invocation layer)
- Add virtual environment detection (`$VIRTUAL_ENV` check) and package availability verification

### Phase 2: Core Transcript Download (User Story 1)
- Implement CLI argument parsing for video ID (with hyphen escaping support)
- Integrate `YouTubeTranscriptFetcher` into CLI
- Implement stdout output (default behavior)
- Implement `--output` flag for file saving
- Add 10-second timeout enforcement

### Phase 3: Error Handling & Environment (User Stories 2 & 4)
- Implement structured multi-line error formatting (FR-010a)
- Add package availability check before transcript fetch (FR-004, FR-005)
- Add `$VIRTUAL_ENV` detection with instructive error messages (FR-008a, FR-008b)
- Handle edge cases: empty video ID, network failures, missing transcripts

### Phase 4: Architecture Integration (User Story 3)
- Verify CLI follows same patterns as `lemmeread-summary-cli` (argument parsing, output handling)
- Reuse `FileHandler` from `LemmereadCore` for output operations
- Ensure error handling aligns with existing error types and messages

### Phase 5: Polish & Testing
- Write comprehensive unit and integration tests
- Create quickstart scenarios for manual testing
- Validate all success criteria (SC-001 through SC-008)

## Key Technical Decisions

1. **Python Integration Method**: Swift `Process` API to invoke `youtube-transcript-api` as subprocess (not embedding Python; maintains separation of concerns)
2. **Virtual Environment**: Detect via `$VIRTUAL_ENV` environment variable; fail fast if not set (standard Python convention)
3. **Error Format**: Structured multi-line output with error type, reason, context (video ID), and suggestion (consistent with clarifications)
4. **Timeout Strategy**: Enforce 10-second timeout on subprocess execution; no automatic retry (user can manually retry)
5. **Output Flexibility**: Default to stdout; optional `--output` flag for file saving (Unix philosophy)

## Dependencies & Prerequisites

- **External Package**: `youtube-transcript-api` Python package (user-installed in their venv)
- **Swift Dependencies**: Existing `LemmereadCore` library (no new external Swift dependencies)
- **Platform**: macOS with Homebrew-managed Python 3.x and activated virtual environment
- **Build System**: Swift Package Manager (existing)

## Acceptance Validation Strategy

| User Story | Success Criteria | Validation Method |
|------------|------------------|-------------------|
| US1: Download Transcript | SC-001, SC-001a, SC-002 | Manual CLI test with known YouTube video IDs |
| US2: Package Check | SC-003 | Test CLI with package not installed |
| US3: Architecture | SC-004 | Code review against `lemmeread-summary-cli` patterns |
| US4: Python Env | SC-006, SC-006a | Test with/without `$VIRTUAL_ENV` set |
| All | SC-005a, SC-005, SC-007, SC-007a, SC-008 | Integration tests covering error paths |

## Risks & Mitigation

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| `youtube-transcript-api` API changes | Medium | High | Pin package version; monitor for deprecations |
| YouTube rate limiting | Medium | Medium | Timeout + error messaging guides users; no retry loop to avoid hammering API |
| Python subprocess failures on macOS | Low | High | Validate `$VIRTUAL_ENV` early; test with multiple Python setups |
| File writing errors | Low | Medium | Reuse existing `FileHandler` error patterns |
| Transcript encoding issues | Low | Low | Package handles UTF-8; Swift string handling standard |

## Timeline Estimate

- **Phase 1 (Setup)**: 2-3 hours (Swift package setup, Python integration layer)
- **Phase 2 (Core Feature)**: 3-4 hours (CLI parsing, output handling, timeout)
- **Phase 3 (Error Handling)**: 3-4 hours (structured errors, environment checks, edge cases)
- **Phase 4 (Integration)**: 1-2 hours (pattern alignment, code review)
- **Phase 5 (Testing & Polish)**: 2-3 hours (unit tests, integration tests, manual validation)

**Total Estimate**: 11-16 hours of development

## Success Definition

✅ Feature is complete when:
1. CLI accepts video ID and outputs transcript within 10 seconds (SC-001)
2. `--output` flag saves to file (SC-001a)
3. Hyphen-escaped video IDs are handled correctly (SC-002)
4. Package availability is checked before execution (SC-003, FR-004)
5. Virtual environment is verified via `$VIRTUAL_ENV` (SC-006, SC-006a)
6. All errors follow structured multi-line format (SC-007a, SC-008)
7. 95% of successful transcript requests complete on first try (SC-005)
8. CLI architecture matches `lemmeread-summary-cli` patterns (SC-004)

All measurable success criteria (SC-001 through SC-008) are met and validated by tests or manual verification.
