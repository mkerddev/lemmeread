# lemmeread-cli

A suite of Swift CLI tools for text processing: summarization and YouTube transcript downloading.

## Overview

lemmeread-cli provides two complementary tools:
- **lemmeread-download-cli**: Download YouTube video transcripts using the youtube-transcript-api
- **lemmeread-summary-cli**: Summarize text files using local LLMs via macOS-native FoundationModels

Both tools share a common core library (`LemmereadCore`) with consistent error handling, validation, and testing patterns.

## Tools

### 1. lemmeread-download-cli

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

### 2. lemmeread-summary-cli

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
- macOS 14.0 or later
- Swift 6.0 or later

### lemmeread-summary-cli
- macOS 26.0 or later (for FoundationModels framework support)
- Apple Silicon (M1/M2/M3 or later) for optimal performance

**Note**: The tool will gracefully handle systems without FoundationModels by providing a clear error message.

### lemmeread-download-cli
- Python 3 with virtual environment
- youtube-transcript-api package (`pip install youtube-transcript-api`)

## Installation & Setup

### Clone & Build

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/lemmeread-cli.git
   cd lemmeread-cli
   ```

2. Build the project:
   ```bash
   swift build -c release
   ```

3. The executables are located at:
   ```
   .build/release/lemmeread-summary-cli
   .build/release/lemmeread-download-cli
   ```

### lemmeread-download-cli Python Setup

Set up Python environment for YouTube transcript downloading:
```bash
python3 -m venv ~/python_envs
source ~/python_envs/bin/activate
pip install youtube-transcript-api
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
├── README.md                        # This file - complete project documentation
├── Sources/
│   ├── lemmeread-summary-cli/       # Summarization CLI entry point
│   │   └── CLI.swift
│   ├── lemmeread-download-cli/      # YouTube transcript CLI entry point
│   │   └── CLI.swift
│   └── LemmereadCore/               # Shared core library
│       ├── CoreLogic.swift          # Main orchestration for summarization
│       ├── FileHandler.swift        # File validation and I/O
│       ├── LLMService.swift         # LLM protocol and implementation
│       ├── TextSummarizer.swift     # Summarization logic
│       └── YouTubeTranscriptFetcher.swift  # YouTube API integration
└── Tests/
    ├── fixtures/                    # Test data files
    └── LemmereadCoreTests/          # Unit tests for core library
        ├── CoreLogicTests.swift
        ├── FileHandlerTests.swift
        ├── LLMServiceTests.swift
        ├── TextSummarizerTests.swift
        └── YouTubeTranscriptFetcherTests.swift
```

## Dependencies

- **FoundationModels**: (macOS built-in) Used for local LLM inference in lemmeread-summary-cli
- **Swift Testing**: (native to Swift 5.9+) Used for unit test framework

## Development

### Adding Tests

All tests should be placed in `Tests/LemmereadCoreTests/` and follow the pattern:
- Mock external services
- Test business logic in isolation
- Use descriptive test names
- Follow Swift Testing conventions

## License

MIT
