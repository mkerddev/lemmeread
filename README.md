# lemmeread-cli

A Swift CLI tool to summarize text files using local LLMs via the macOS-native FoundationModels framework.

## Features

- **Local & Offline**: All text summarization happens locally on your machine without internet connectivity.
- **FoundationModels Integration**: Leverages the macOS-native FoundationModels framework for efficient local LLM inference.
- **File Support**: Accepts `.txt`, `.md`, and `.markdown` files (up to 1MB).
- **Smart Compression**: Default prompt targets 25-30% of original length while preserving key facts.
- **Customizable Prompts**: Optional custom system prompt for tailored summarization.
- **Comprehensive Validation**: File type checking, size limits, empty file detection, and clear error messages.
- **Clean Architecture**: Business logic separated into a core library with comprehensive unit tests (39 tests covering all business logic).

## Requirements

- macOS 26.0 or later (for FoundationModels framework support)
- Swift 6.0 or later
- Apple Silicon (M1/M2/M3 or later) for optimal performance

**Note**: The tool will gracefully handle systems without FoundationModels by providing a clear error message.

## Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/lemmeread-cli.git
   cd lemmeread-cli
   ```

2. Build the project:
   ```bash
   swift build -c release
   ```

3. The executable is located at:
   ```
   .build/release/lemmeread-cli
   ```

## Usage

### Basic Summarization

Summarize a text file with the default prompt:

```bash
lemmeread-cli --file document.txt
lemmeread-cli -f article.md
```

### Custom Summarization Prompt

Provide a custom system prompt for specific summarization styles:

```bash
lemmeread-cli --file document.txt --prompt "Summarize in exactly 3 paragraphs"
lemmeread-cli -f article.md -p "Extract only the main findings"
```

### Help

```bash
lemmeread-cli --help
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

The tool provides clear, actionable error messages for common issues:

- **Unsupported file type**: "Unsupported file type: .pdf. Supported types: .txt, .md, .markdown"
- **File not found**: "File not found: /path/to/file.txt"
- **File too large**: "File exceeds 1MB limit"
- **Empty file**: Outputs "No content to summarize" (not an error, exits with code 0)
- **Missing arguments**: "Missing required argument: --file"

All errors are output to `stderr` with non-zero exit codes.

## Project Structure

- `Sources/lemmeread-cli`: CLI entry point and argument handling
- `Sources/LemmereadCore`: Core business logic including:
  - `CoreLogic.swift`: Main orchestration logic
  - `LLMService.swift`: LLM service protocol and local implementation
  - `TextSummarizer.swift`: Text summarization logic with default/custom prompts
  - `FileHandler.swift`: File validation and reading
- `Tests/LemmereadCoreTests`: Unit tests for business logic

## Testing

Run the test suite:

```bash
swift test
```

The test suite includes 39 tests across 4 test suites:

### FileHandler Tests (T018-T021)
- File type validation (.txt, .md, .markdown accepted; .pdf, .docx rejected)
- File existence checking
- File size validation (1MB limit)
- Empty file detection (zero-byte and whitespace-only files)

### TextSummarizer Tests (T022-T025)
- Default prompt usage and 25-30% compression target
- Custom prompt injection and override behavior
- LLM response handling

### CoreLogic Tests (T026-T031)
- Happy path summarization for .txt, .md, .markdown files
- Error propagation (invalid type, not found, too large)
- Empty file special handling

### LLMService Tests (T032-T033)
- Protocol conformance verification
- Mock LLM service functionality
- Error types and descriptive messages

**Test Framework**: Swift Testing (native Swift 5.9+)
**Test Philosophy**: Business logic only, no integration or CLI tests (per project constitution)

## Dependencies

- **FoundationModels**: (macOS built-in) Used for local LLM inference

## Development

### Project Setup

This is a Swift Package Manager project. Ensure you have Swift 6.0 or later installed.

### Adding Tests

All tests should be placed in `Tests/LemmereadCoreTests/` and follow the pattern:
- Mock external services
- Test business logic in isolation
- Use descriptive test names

## License

MIT
