# lemmeread

A Swift monorepo for text processing and YouTube transcript management, featuring local LLM summarization, transcript downloading, and a REST API for multi-platform access.

## Overview

lemmeread is organized as a monorepo with the following projects:

1. **LemmereadCore**: Shared business logic library for summarization, file handling, and LLM integration (reused by CLI and REST API)
2. **lemmeread-summary-cli**: macOS CLI for text summarization using local LLMs via FoundationModels
3. **lemmeread-download-cli**: macOS CLI for downloading YouTube video transcripts
4. **lemmeread-rest-api**: REST API server (Swift Hummingbird) providing multi-platform access to core functionality

All projects follow clean architecture principles with comprehensive testing and consistent error handling.

## Projects

### 1. lemmeread-summary-cli

Summarize text files using local LLMs via the macOS-native FoundationModels framework.

**Features**:
- **Local & Offline**: All text summarization happens locally on your machine without internet connectivity.
- **FoundationModels Integration**: Leverages the macOS-native FoundationModels framework for efficient local LLM inference.
- **File Support**: Accepts `.txt`, `.md`, and `.markdown` files (up to 1MB).
- **Smart Compression**: Default prompt targets 25-30% of original length while preserving key facts.
- **Customizable Prompts**: Optional custom system prompt for tailored summarization.

#### Architecture

- **CLI Layer** (`Sources/lemmeread-summary-cli/CLI.swift`): Handles argument parsing, user interaction, and output formatting
- **Service Layer** (`Sources/LemmereadCore/TextSummarizer.swift`): Encapsulates summarization logic and prompt management
- **Shared Components** (`LemmereadCore`): Provides file validation, LLM integration, and error handling

#### Usage

**Basic Summarization**:
```bash
lemmeread-summary-cli --file document.txt
lemmeread-summary-cli -f article.md
```

**Custom Summarization Prompt**:
```bash
lemmeread-summary-cli --file document.txt --prompt "Summarize in exactly 3 paragraphs"
lemmeread-summary-cli -f article.md -p "Extract only the main findings"
```

**Help**:
```bash
lemmeread-summary-cli --help
```

### 2. lemmeread-download-cli

Download YouTube video transcripts using the youtube-transcript-api Python package.

**Features**:
- **YouTube Integration**: Fetches transcripts from any YouTube video with captions
- **Output Flexibility**: Output to stdout or save to file with `--output` flag
- **Environment Detection**: Automatic Python virtual environment validation
- **Fast Validation**: Sub-500ms error responses with actionable suggestions
- **Timeout Protection**: 10-second limit on all API requests

#### Architecture

- **CLI Layer** (`Sources/lemmeread-download-cli/CLI.swift`): Handles argument parsing, user interaction, and output formatting
- **Service Layer** (`Sources/LemmereadCore/YouTubeTranscriptFetcher.swift`): Encapsulates YouTube API interaction and error handling
- **Shared Components** (`LemmereadCore`): Reuses `FileHandler` for file I/O operations

#### Design Decisions

1. **Python Integration**: Uses Swift's `Process` API to invoke `youtube-transcript-api` as a subprocess, maintaining separation of concerns
2. **Error Handling**: Structured multi-line error messages with type, reason, context, and actionable suggestions
3. **Timeout Protection**: 10-second timeout on all API requests to prevent hanging
4. **Virtual Environment Detection**: Validates Python environment via `$VIRTUAL_ENV` before execution

#### Usage

**Prerequisites**:
1. Python 3 with virtual environment
2. youtube-transcript-api package installed
3. Active virtual environment

Setup:
```bash
python3 -m venv ~/python_envs
source ~/python_envs/bin/activate
pip install youtube-transcript-api
```

**Download Transcript to stdout**:
```bash
lemmeread-download-cli X1L1Hd3xfrU
```

**Save to File**:
```bash
lemmeread-download-cli X1L1Hd3xfrU --output transcript.txt
```

**Video IDs with Leading Hyphen**:
```bash
lemmeread-download-cli "\-ib8tHqVKMc"
```

**Help**:
```bash
lemmeread-download-cli --help
```

### 3. lemmeread-rest-api

A lightweight REST API server (Swift Hummingbird) that provides multi-platform access to summarization and transcript downloading. The API orchestrates background jobs, manages state in SQLite, and integrates with the existing CLI tools.

**Features**:
- **Job Queue Management**: Submit jobs via HTTP, monitor status, and retrieve results asynchronously
- **Background Job Orchestration**: Coordinates transcript downloading and summarization workflows
- **Persistent Storage**: SQLite database for job queue and transcript storage
- **Error Tracking**: Comprehensive error logging and user-friendly error responses
- **Platform-Agnostic**: Runs on macOS and Linux (x86_64 and ARM64)

#### Architecture

- **HTTP Layer** (`Sources/lemmeread-rest-api/Handlers/`): Request routing, validation, and response formatting
- **Service Layer** (`Sources/lemmeread-rest-api/Services/`): Database operations, CLI invocation, background job orchestration
- **Data Models** (`Sources/lemmeread-rest-api/Models/`): API response types and database entities
- **Database** (`Sources/lemmeread-rest-api/Database/`): SQLite schema and migrations
- **Core Integration** (`LemmereadCore`): Business logic reuse from summary-cli and download-cli

#### Key Endpoints

**POST /api/v1/summarize**
- Submit a YouTube URL for transcript download and summarization
- Returns: `{ task_id, status, created_at }`
- Response time: <500ms (job queued, processing happens asynchronously)

**GET /api/v1/jobs**
- Retrieve all submitted jobs with status
- Query parameters: `status` (optional), pagination support

**GET /api/v1/jobs/{task_id}**
- Get status and details for a specific job

**GET /api/v1/transcripts**
- Retrieve all completed transcripts

**GET /api/v1/transcripts/{transcript_id}**
- Get a specific completed transcript with summary

**DELETE /api/v1/jobs/{task_id}**
- Cancel or remove a job

**DELETE /api/v1/transcripts/{transcript_id}**
- Remove a transcript from storage

#### Database Schema

**queued_tasks**: Tracks job submissions and processing state
- `task_id` (UUID, primary key)
- `video_url` (original YouTube URL)
- `video_id` (extracted video ID)
- `status` (pending, downloading, summarizing, completed, failed)
- `error_reason` (if status=failed)
- `created_at`, `updated_at` (timestamps)

**transcripts**: Stores downloaded and summarized content
- `transcript_id` (UUID, primary key)
- `task_id` (foreign key to queued_tasks)
- `raw_transcript` (downloaded content)
- `summary` (summarized content)
- `created_at`

#### Usage

**Start the API server**:
```bash
swift run lemmeread-rest-api
```

Server listens on `http://localhost:8080` by default.

**Submit a job** (curl example):
```bash
curl -X POST http://localhost:8080/api/v1/summarize \
  -H "Content-Type: application/json" \
  -d '{"video_url": "https://www.youtube.com/watch?v=X1L1Hd3xfrU"}'
```

**Check job status**:
```bash
curl http://localhost:8080/api/v1/jobs/{task_id}
```

**Get completed transcript**:
```bash
curl http://localhost:8080/api/v1/transcripts/{transcript_id}
```

## Shared Architecture & Features

### Core Principles
- **Comprehensive Validation**: File type checking, size limits, empty file detection, and clear error messages.
- **Clean Architecture**: Business logic separated into a core library (`LemmereadCore`) with comprehensive unit tests.
- **Consistent Error Handling**: Structured error messages with suggestions across all tools.
- **Modern Swift**: Uses async/await for concurrent operations and Swift Testing framework.

### LemmereadCore Library
Located in `Sources/LemmereadCore/`, provides:
- `FileHandler.swift`: File validation, reading, and writing
- `TextSummarizer.swift`: Summarization logic with default/custom prompts
- `LLMService.swift`: LLM service protocol and local implementation
- `YouTubeTranscriptFetcher.swift`: YouTube transcript API integration
- `CoreLogic.swift`: Main orchestration logic for summarization

## System Requirements

### Global
- macOS 14.0 or later (for CLI tools and REST API on macOS)
- Linux (Debian/Ubuntu) for REST API deployment
- Swift 6.0 or later

### lemmeread-summary-cli
- macOS 14.0 or later with FoundationModels framework
- Apple Silicon (M1/M2/M3 or later) recommended for optimal performance

**Note**: The tool will gracefully handle systems without FoundationModels by providing a clear error message.

### lemmeread-download-cli
- Python 3 with virtual environment
- youtube-transcript-api package (`pip install youtube-transcript-api`)

### lemmeread-rest-api
- macOS 14.0+ or Linux (x86_64/ARM64)
- Both CLI tools must be available on system PATH
- Database storage (SQLite, embedded)

## Installation & Setup

### Clone & Build

1. Clone the repository:
   ```bash
   git clone https://github.com/mkerddev/lemmeread.git
   cd lemmeread
   ```

2. Build all projects (or individual executables):
   ```bash
   # Build all
   swift build -c release

   # Build specific project
   swift build -c release -product lemmeread-summary-cli
   swift build -c release -product lemmeread-download-cli
   swift build -c release -product lemmeread-rest-api
   ```

3. The executables are located at:
   ```
   .build/release/lemmeread-summary-cli
   .build/release/lemmeread-download-cli
   .build/release/lemmeread-rest-api
   ```

### lemmeread-download-cli Python Setup

Set up Python environment for YouTube transcript downloading:
```bash
python3 -m venv ~/python_envs
source ~/python_envs/bin/activate
pip install youtube-transcript-api
```

### lemmeread-rest-api Configuration

The API server requires both CLI tools to be accessible. Before running:

1. Ensure `lemmeread-summary-cli` and `lemmeread-download-cli` are built and on PATH:
   ```bash
   export PATH="$PATH:$(pwd)/.build/release"
   ```

2. Optional: Configure API server settings (port, database location) via environment variables or configuration file

3. Start the server:
   ```bash
   swift run lemmeread-rest-api
   ```

## Default Summarization Prompt

If no custom prompt is provided, the following default is used:

```
You are a professional summarizer. Your task is to create concise, informative summaries of given text.

Guidelines:
- Compress the text to 25-30% of its original length
- Keep the summary brief and focused on key points
- Use bullet points when summarizing lists or multiple items on the same topic
- Preserve only important details and facts
- Use clear, professional language
- Do not add any information not present in the original text
```

## Error Handling

### General Error Patterns

All tools follow consistent error handling with structured messages including:
- Error type and description
- Reason for the error
- Relevant context (file path, video ID, etc.)
- Actionable suggestions for resolution

### lemmeread-summary-cli Errors

- **Unsupported file type**: "Unsupported file type: .pdf. Supported types: .txt, .md, .markdown"
- **File not found**: "File not found: /path/to/file.txt"
- **File too large**: "File exceeds 1MB limit"
- **Empty file**: Outputs "No content to summarize" (not an error, exits with code 0)
- **Missing arguments**: "Missing required argument: --file"

### lemmeread-download-cli Errors

- **Virtual environment not active**: Displays activation command
- **Package not installed**: Shows installation instructions
- **Invalid video ID**: Validates format before API call
- **Network timeout**: 10-second limit with retry suggestion
- **No transcript available**: Indicates captions disabled

All errors are output to `stderr` with non-zero exit codes.

## Project Structure

```
.
├── Package.swift                    # Swift package manifest
├── README.md                        # This file
├── LICENSE.md                       # Project license
├── Sources/
│   ├── lemmeread-summary-cli/       # Text summarization CLI
│   │   └── CLI.swift
│   ├── lemmeread-download-cli/      # YouTube transcript download CLI
│   │   └── CLI.swift
│   ├── lemmeread-rest-api/          # REST API server
│   │   ├── main.swift
│   │   ├── Models/
│   │   │   ├── APIResponse.swift
│   │   │   ├── QueuedTask.swift
│   │   │   └── Transcript.swift
│   │   ├── Handlers/
│   │   │   ├── SummarizeHandler.swift
│   │   │   ├── JobsHandler.swift
│   │   │   ├── JobByIdHandler.swift
│   │   │   ├── TranscriptsHandler.swift
│   │   │   ├── TranscriptByIdHandler.swift
│   │   │   ├── DeleteJobHandler.swift
│   │   │   └── DeleteTranscriptHandler.swift
│   │   ├── Services/
│   │   │   ├── DatabaseService.swift
│   │   │   ├── CLIService.swift
│   │   │   ├── CLIServiceImpl.swift
│   │   │   ├── BackgroundJobOrchestrator.swift
│   │   │   └── VideoIDExtractor.swift
│   │   └── Database/
│   │       ├── schema.sql
│   │       └── Migrations.swift
│   └── LemmereadCore/               # Shared core library
│       ├── CoreLogic.swift
│       ├── FileHandler.swift
│       ├── LLMService.swift
│       ├── TextSummarizer.swift
│       └── YouTubeTranscriptFetcher.swift
├── Tests/
│   ├── fixtures/                    # Test data files
│   │   ├── test-sample.md
│   │   ├── test-sample.txt
│   │   └── test-short.txt
│   ├── LemmereadCoreTests/          # Unit tests for core library
│   │   ├── CoreLogicTests.swift
│   │   ├── FileHandlerTests.swift
│   │   ├── LLMServiceTests.swift
│   │   ├── TextSummarizerTests.swift
│   │   └── YouTubeTranscriptFetcherTests.swift
│   └── lemmeread-rest-apiTests/     # Integration tests for REST API
│       ├── SummarizeHandlerTests.swift
│       ├── JobsHandlerTests.swift
│       ├── JobByIdHandlerTests.swift
│       ├── TranscriptsHandlerTests.swift
│       ├── TranscriptByIdHandlerTests.swift
│       ├── VideoIDExtractorTests.swift
│       ├── CLIServiceTests.swift
│       ├── DatabaseServiceTests.swift
│       └── BackgroundJobOrchestratorTests.swift
└── specs/
    ├── 001-text-summarization/      # Summarization feature spec & docs
    ├── 002-video-download/          # Download feature spec & docs
    └── 003-rest-api/                # REST API feature spec & docs
```

## Dependencies

### Swift Packages
- **Hummingbird**: HTTP server framework for REST API (v2.0.0+)
- **GRDB**: SQLite database library for REST API (v6.0.0+)
- **Swift Testing**: Native Swift unit test framework (built-in, Swift 5.9+)

### External
- **FoundationModels**: macOS built-in framework for local LLM inference
- **Python 3**: For YouTube transcript API (via subprocess in download-cli)

## Development

### Running Tests

Run all tests:
```bash
swift test
```

Run tests for a specific target:
```bash
swift test --filter LemmereadCoreTests
swift test --filter lemmeread-rest-apiTests
```

### Adding Tests

All tests should follow these patterns:
- Mock external services using protocol-based abstractions
- Test business logic in isolation
- Use descriptive test names
- Follow Swift Testing conventions

### Architecture & Design Principles

The lemmeread project adheres to the **lemmeread Monorepo Constitution** (see `.specify/memory/constitution.md`). Key principles:

1. **Local-First & Offline-Only**: All processing happens locally on the user's device. YouTube transcript API is the only approved external dependency (core functionality has no local alternative).

2. **Clean Architecture: Multi-Project Separation**:
   - **LemmereadCore**: Platform-agnostic business logic (testable, reusable)
   - **CLI Projects**: Thin entry points for argument parsing and I/O
   - **REST API**: HTTP contract wrapper around LemmereadCore logic
   - **iOS App**: UI/UX layer consuming REST API (not in this monorepo)

3. **Protocol-Based Abstraction**: External dependencies (LLMService, file I/O, CLI subprocess calls) are defined as protocols, enabling:
   - Easy mocking for testing
   - Future swappable implementations
   - Platform-agnostic core library

4. **Unit Tests Only—Business Logic Only**: Tests cover business logic exclusively. External service calls are mocked. Integration tests validate API endpoints and CLI invocation.

5. **Single Responsibility**: Each module has one clear purpose; shared logic belongs in LemmereadCore.

For more details, see the constitution and feature specifications in `specs/`.

## Feature Documentation

Each feature is documented in its own directory under `specs/`:

- **`specs/001-text-summarization/`**: Text file summarization using local LLMs
  - `plan.md`: Implementation plan and architecture
  - `spec.md`: Feature specification
  - `tasks.md`: Task breakdown for implementation
  - `checklists/requirements.md`: Acceptance criteria

- **`specs/002-video-download/`**: YouTube transcript downloading
  - `plan.md`: Implementation plan
  - `spec.md`: Feature specification
  - `quickstart.md`: Quick reference guide
  - `tasks.md`: Task breakdown

- **`specs/003-rest-api/`**: REST API server for multi-platform access
  - `plan.md`: Implementation plan and architecture
  - `spec.md`: Feature specification
  - `data-model.md`: Database schema and relationships
  - `contracts/`: HTTP endpoint contracts and test requirements
  - `tasks.md`: Task breakdown

## License

MIT
