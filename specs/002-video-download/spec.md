# Feature Specification: YouTube Video Transcript Download CLI

**Feature Branch**: `002-video-download`
**Created**: December 7, 2025
**Status**: Draft
**Input**: User description: "video transcript download feature. we should have a new CLI, `lemmeread-download-cli`, that should use the same LemmereadCore as the other CLI (`lemmeread-summary-cli`). the new CLI must use a python package under the hood, `https://github.com/jdepoix/youtube-transcript-api`. it should accept youtube video URL, such as `tib8tHqVKMc`. when video URL begins with a hyphen (`-`), it should be escaped like so: "\-ib8tHqVKMc". the way package is called: `youtube_transcript_api X1L1Hd3xfrU --format text > summary.txt`. note that because macos system python env is externally managed if it was installed via homebrew, so the environment must be properly set (normally done via the following command: `python3 -m venv ~/python_envs && source ~/python_envs/bin/activate`). CLI should check if youtube_transcript_api package is available first."

## Clarifications

### Session December 7, 2025

- Q: Should the CLI output transcripts to stdout by default, or save to a file? → A: Support both with flag – Default to stdout; add `--output <path>` flag to save to file when requested.
- Q: How should the CLI behave on network errors, rate limiting, or API failures? → A: Fail fast with clear error message including API error details and suggestions; set 10-second timeout for API requests.
- Q: Should the CLI auto-detect Python venv or assume pre-activation? → A: Auto-detect from `$VIRTUAL_ENV` environment variable; error if variable not set.
- Q: What information should error messages include? → A: Structured multi-line format with error type, reason, failed video ID, and actionable suggestion.
- Q: How should the CLI handle videos without available transcripts? → A: Structured error with error type, video ID, reason (captions disabled/unavailable), and note that manual transcription is an alternative.

## User Scenarios & Testing *(mandatory)*

<!--
  IMPORTANT: User stories should be PRIORITIZED as user journeys ordered by importance.
  Each user story/journey must be INDEPENDENTLY TESTABLE - meaning if you implement just ONE of them,
  you should still have a viable MVP (Minimum Viable Product) that delivers value.

  Assign priorities (P1, P2, P3, etc.) to each story, where P1 is the most critical.
  Think of each story as a standalone slice of functionality that can be:
  - Developed independently
  - Tested independently
  - Deployed independently
  - Demonstrated to users independently
-->

### User Story 1 - Download Transcript from YouTube Video (Priority: P1)

As a user with a YouTube video URL, I want to download the video's transcript so that I can access the text content without watching the full video or using manual transcription services.

**Why this priority**: This is the core functionality of the feature and the primary use case. Without this capability, the feature cannot deliver any value.

**Independent Test**: Can be fully tested by running the CLI with a valid YouTube video ID and verifying that the transcript is successfully retrieved and output to a file, delivering the complete transcript text.

**Acceptance Scenarios**:

1. **Given** a valid YouTube video ID (e.g., `X1L1Hd3xfrU`), **When** the user runs `lemmeread-download-cli X1L1Hd3xfrU`, **Then** the transcript is successfully downloaded and displayed or saved to output.
2. **Given** a YouTube video URL that begins with a hyphen, **When** the user properly escapes it (e.g., `lemmeread-download-cli "\-ib8tHqVKMc"`), **Then** the transcript is successfully downloaded without treating the hyphen as a CLI flag.
3. **Given** the `youtube-transcript-api` package is installed and available, **When** the user runs the CLI, **Then** the underlying Python package is invoked with proper arguments and format options.

---

### User Story 2 - Verify Package Availability (Priority: P1)

As a developer or end-user, I want the CLI to check that the required `youtube-transcript-api` Python package is available before attempting to fetch transcripts so that I receive clear feedback if my environment is not properly configured.

**Why this priority**: This is critical to provide users with actionable error messages early. If the package isn't available, the feature cannot function, so users need immediate, clear feedback.

**Independent Test**: Can be fully tested by running the CLI when `youtube-transcript-api` is not installed and verifying that a clear error message is displayed, or by testing with the package available and verifying the fetch proceeds normally.

**Acceptance Scenarios**:

1. **Given** the `youtube-transcript-api` package is not installed, **When** the user runs the CLI, **Then** a clear error message is displayed indicating the package must be installed and providing guidance on how to set up the Python environment.
2. **Given** the `youtube-transcript-api` package is installed and available, **When** the user runs the CLI, **Then** the check passes silently and execution proceeds to fetch the transcript.

---

### User Story 3 - Integrate with LemmereadCore Architecture (Priority: P1)

As a maintainer of the project, I want the new `lemmeread-download-cli` to follow the same architecture and patterns as the existing `lemmeread-summary-cli` so that the codebase remains consistent and the core logic is reusable.

**Why this priority**: Architectural consistency is essential for maintainability, code reuse, and reducing technical debt. Using shared `LemmereadCore` components ensures the feature integrates smoothly with the existing system.

**Independent Test**: Can be fully tested by verifying that the new CLI imports and uses `LemmereadCore` components in the same way as `lemmeread-summary-cli`, with proper file handling, error handling, and output patterns.

**Acceptance Scenarios**:

1. **Given** the new CLI implementation, **When** reviewed against the `lemmeread-summary-cli` structure, **Then** both CLIs share the same `LemmereadCore` and follow equivalent patterns for initialization, input handling, and output.
2. **Given** a new CLI is created as `Sources/lemmeread-download-cli/CLI.swift`, **When** it runs, **Then** it uses `LemmereadCore` components for common operations, maintaining architectural consistency.

---

### User Story 4 - Handle Python Environment Configuration (Priority: P2)

As a macOS user with a Homebrew-managed Python environment, I want the CLI to properly handle Python virtual environment configuration so that it works correctly with externally-managed system Python installations.

**Why this priority**: While important for macOS compatibility, this is not the core transcript-fetching functionality. However, it's necessary for the feature to work reliably on macOS systems with Homebrew-managed Python.

**Independent Test**: Can be fully tested by running the CLI on a macOS system with Homebrew Python and verifying that the Python virtual environment is properly detected and used, or by testing with a misconfigured environment and verifying appropriate error handling.

**Acceptance Scenarios**:

1. **Given** a user has activated a Python virtual environment (e.g., `~/python_envs`), **When** the CLI runs, **Then** it correctly uses the activated environment to invoke the `youtube-transcript-api` package.
2. **Given** a user has not activated a Python virtual environment, **When** the CLI runs, **Then** it provides clear guidance on setting up the environment or automatically attempts to use a reasonable default path.

---

### Edge Cases

- What happens when a user provides an invalid or non-existent YouTube video ID?
- How does the system handle network errors or API rate limiting from YouTube?
- What occurs when a YouTube video has captions disabled or no transcript available?
- How does the CLI behave when given malformed or empty input?
- What happens when the Python package is outdated or incompatible?
- How does the system handle special characters or Unicode in video IDs?

## Requirements *(mandatory)*

<!--
  ACTION REQUIRED: The content in this section represents placeholders.
  Fill them out with the right functional requirements.
-->

### Functional Requirements

- **FR-001**: System MUST accept a YouTube video ID as a command-line argument to the `lemmeread-download-cli` CLI.
- **FR-002**: System MUST support escaping of video IDs that begin with a hyphen (e.g., `\-ib8tHqVKMc`) to prevent them from being interpreted as CLI flags.
- **FR-003**: System MUST invoke the `youtube-transcript-api` Python package with the format option `--format text` to retrieve transcripts.
- **FR-004**: System MUST check for the availability of the `youtube-transcript-api` Python package before attempting to download a transcript.
- **FR-005**: System MUST provide a clear, actionable error message if the `youtube-transcript-api` package is not installed, including guidance on how to install it and set up the Python environment.
- **FR-006**: System MUST use the shared `LemmereadCore` library for common operations such as file handling, error handling, and output management.
- **FR-007**: System MUST output the transcript to stdout by default in plain text format.
- **FR-007a**: System MUST support an optional `--output <path>` CLI flag to save the transcript to a file at the specified path instead of stdout.
- **FR-008**: System MUST handle Python virtual environment configuration to work with Homebrew-managed Python on macOS.
- **FR-008a**: System MUST check the `$VIRTUAL_ENV` environment variable to verify that a Python virtual environment is active before attempting to invoke the `youtube-transcript-api` package.
- **FR-008b**: System MUST display a clear error message if `$VIRTUAL_ENV` is not set, instructing users to activate their Python virtual environment. If no virtual environment exists, suggest: `python3 -m venv ~/python_envs && source ~/python_envs/bin/activate` (or equivalent for their setup).
- **FR-009**: System MUST validate that the provided YouTube video ID is not empty and matches expected format (11 alphanumeric characters, hyphens, or underscores; regex: `^[a-zA-Z0-9_-]{11}$`) before attempting to fetch a transcript.
- **FR-010**: System MUST provide clear error messages for invalid input, network failures, or unavailable transcripts.
- **FR-010a**: System MUST format error messages with the following structure on separate lines: error type (e.g., `Error: Invalid Video ID`), reason (e.g., `Video ID is empty or malformed`), context (the video ID that caused the error), and actionable suggestion (e.g., `Verify the video ID and try again`).
- **FR-011**: System MUST enforce a 10-second timeout for all API requests to the YouTube transcript service and display a clear error message if the timeout is exceeded.
- **FR-012**: System MUST handle the case when a video has no available transcript (captions disabled or not auto-generated) by displaying a structured error message that includes the video ID, the reason (e.g., "No captions available"), and a note that manual transcription services are an alternative.

### Key Entities

- **YouTube Video ID**: A unique identifier for a YouTube video (typically 11 alphanumeric characters). May be provided as a bare ID or as part of a full URL. Must support proper escaping when it begins with a hyphen.
- **Transcript**: The text content extracted from a YouTube video's captions, returned by the `youtube-transcript-api` package in plain text format.
- **CLI Invocation**: The command-line interface provided by `lemmeread-download-cli` that accepts a video ID and returns or saves the transcript.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-005**: Users can successfully download a YouTube video transcript by running `lemmeread-download-cli [video-id]` and receive the complete transcript text on stdout within 10 seconds for videos with available captions. Success rate: ≥95% of API requests with valid video IDs, active Python venv, and installed `youtube-transcript-api` package complete without error on first attempt.
- **SC-001a**: Users can save output to a file by running `lemmeread-download-cli [video-id] --output [path]` and the transcript is successfully written to the specified file path.
- **SC-002**: The CLI correctly handles escaped video IDs (beginning with `-`) and retrieves transcripts without treating the escaped hyphen as a CLI flag.
- **SC-003**: When the `youtube-transcript-api` package is not installed, the CLI provides a clear, actionable error message within 1 second, including instructions for environment setup.
- **SC-004**: The new CLI follows the same architectural patterns and code organization as `lemmeread-summary-cli`, enabling code reuse and maintaining 90%+ consistency in error handling and output formatting.
- **SC-005**: 95% of transcript download attempts succeed on first try when the video has publicly available captions.
- **SC-005a**: When network errors, rate limiting, or timeouts occur, the CLI displays a clear error message within 1 second that includes the reason for failure and actionable suggestions (e.g., check video availability, verify network connectivity, retry later).
- **SC-006**: The CLI works correctly on macOS systems with Homebrew-managed Python when a virtual environment is properly activated (detected via `$VIRTUAL_ENV`).
- **SC-006a**: When `$VIRTUAL_ENV` is not set (no virtual environment is active), the CLI provides a clear error message within 500ms that includes the exact activation command users should run.
- **SC-007**: Invalid or missing video IDs are caught and communicated to users with helpful error messages in under 500ms.
- **SC-007a**: Error messages follow a structured, multi-line format that includes: error type, specific reason, the video ID that caused the failure, and an actionable suggestion for resolution.
- **SC-008**: When a video has no available transcript (captions disabled or not auto-generated), the CLI displays a structured error message that identifies the video ID, explains why no transcript is available, and notes that manual transcription is an alternative.

## Assumptions

- YouTube videos must have publicly available captions or transcripts for the feature to work.
- Users are responsible for maintaining a properly configured Python virtual environment on their macOS system.
- The `youtube-transcript-api` package is installed and accessible within the user's Python environment.
- The CLI will inherit error handling and output management patterns from the existing `LemmereadCore` library.
- The feature focuses on downloading transcripts; processing, summarization, or transformation of transcripts is out of scope for this specification.
