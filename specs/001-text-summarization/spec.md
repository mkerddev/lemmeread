# Feature Specification: Text Summarization with Local LLMs

**Feature Branch**: `001-text-summarization`
**Created**: 2025-12-07
**Status**: Draft
**Input**: User description: "A Swift CLI tool to summarize given text using LLMs available through MacOS-native FoundationModels framework. The tool accepts required 'file' and optional 'prompt' parameters. `file` contains the text to summarize, and could be of type txt or md (markdown). `prompt` is the system prompt given to LLMs for summarizing text. If not exists, default prompt is used. Default prompt should be brief (summarize given text, use bullet points if text lists several things on a certain subject, etc)"

## Clarifications

### Session 2025-12-07

- Q: Default prompt specificity (target length) → A: Default prompt MUST target 25-30% of original length with bullet points for lists, facts only, professional tone
- Q: Empty file handling → A: Return "No content to summarize" to stdout, exit(0)
- Q: Large file handling (>1MB) → A: Reject files over 1MB with error "File exceeds 1MB limit", exit(1)## User Scenarios & Testing *(mandatory)*

### User Story 1 - Summarize Text File with Default Prompt (Priority: P1)

User has a text file (`.txt` or `.md`) they want summarized. They run the CLI tool with the file path and receive a concise summary using the default summarization prompt that focuses on brevity and bullet points for lists.

**Why this priority**: This is the core MVP feature. Without this, the tool provides no value. It demonstrates the complete workflow: file input → LLM processing → summarized output.

**Independent Test**: Can be fully tested by providing a `.txt` or `.md` file and verifying the CLI produces a coherent summary using the default prompt.

**Acceptance Scenarios**:

1. **Given** a valid `.txt` file exists with readable content, **When** user runs `lemmeread-cli --file path/to/file.txt`, **Then** system outputs a concise summary to stdout
2. **Given** a valid `.md` file exists with readable content, **When** user runs `lemmeread-cli --file path/to/file.md`, **Then** system outputs a concise summary to stdout
3. **Given** text contains a list of items under a topic, **When** summarization completes, **Then** summary uses bullet points for that section
4. **Given** a `.txt` file with multiple paragraphs, **When** summarization completes, **Then** summary preserves key facts and reduces length by at least 50%

---

### User Story 2 - Summarize with Custom System Prompt (Priority: P2)

User wants to summarize text using a custom system prompt instead of the default. They provide both file and prompt parameters and receive a summary tailored to their specific instructions.

**Why this priority**: High value for power users and domain-specific use cases. Enables flexibility without requiring CLI changes. Logically independent from US1—adds optionality.

**Independent Test**: Can be fully tested by providing a file + custom prompt and verifying the LLM uses the custom prompt for summarization.

**Acceptance Scenarios**:

1. **Given** a valid `.txt` file and a custom prompt string, **When** user runs `lemmeread-cli --file path/to/file.txt --prompt "Summarize in 3 bullet points"`, **Then** system outputs summary following the custom prompt instructions
2. **Given** user omits `--prompt` parameter, **When** system processes the file, **Then** default prompt is used instead
3. **Given** a custom prompt is provided, **When** summarization completes, **Then** the custom prompt was sent to the LLM (testable via mock)

---

### User Story 3 - Error Handling for Unsupported Files (Priority: P1)

User accidentally tries to summarize a file of unsupported type (`.pdf`, `.docx`, `.jpg`, etc.). System rejects it with a clear error message indicating supported formats.

**Why this priority**: Critical for usability. Users need immediate feedback about what went wrong and how to fix it. Prevents silent failures or unexpected behavior.

**Independent Test**: Can be fully tested by attempting to summarize an unsupported file type and verifying an appropriate error message is displayed.

**Acceptance Scenarios**:

1. **Given** a `.pdf` file path is provided, **When** user runs `lemmeread-cli --file path/to/file.pdf`, **Then** system outputs error to stderr: "Unsupported file type: .pdf. Supported types: .txt, .md, .markdown"
2. **Given** a `.docx` file path is provided, **When** user runs the tool, **Then** error is displayed and exit code is non-zero
3. **Given** user provides a path to a non-existent file, **When** user runs the tool, **Then** system outputs error to stderr: "File not found: path/to/file"

---

### User Story 4 - Argument Validation (Priority: P1)

User forgets to provide the required `--file` argument or provides incomplete arguments. System displays a helpful usage message and/or error.

**Why this priority**: Essential for user experience. Prevents confusion about how to use the tool. Blocks merge if missing.

**Independent Test**: Can be fully tested by running the tool with missing or invalid arguments and verifying appropriate error/help output.

**Acceptance Scenarios**:

1. **Given** user runs `lemmeread-cli` with no arguments, **When** command executes, **Then** error message indicates `--file` is required
2. **Given** user runs `lemmeread-cli --help`, **When** command executes, **Then** usage information is displayed showing all options
3. **Given** user provides `--file` without a value (e.g., `lemmeread-cli --file`), **When** command executes, **Then** error indicates argument requires a value

---

### Edge Cases

- What happens when a file is empty? → System outputs "No content to summarize" to stdout and exits with code 0
- What happens when file is very large (>1MB)? → System rejects with error to stderr: "File exceeds 1MB limit" and exits with code 1
- What happens when LLM framework is unavailable on the system? → System provides clear error indicating FoundationModels not available
- What happens when custom prompt is an empty string? → System uses empty prompt (LLM behavior may vary, but shouldn't crash)
- What happens when file path contains special characters or spaces? → System should handle correctly (shell-escaped paths)

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST accept a required `--file` argument containing a valid file path to a `.txt`, `.md`, or `.markdown` file
- **FR-002**: System MUST accept an optional `--prompt` argument containing a custom system prompt for summarization
- **FR-003**: System MUST read the file content from the provided file path and validate file type
- **FR-004**: System MUST use the default summarization prompt if `--prompt` is not provided. Default prompt MUST target 25-30% of original length, use bullet points for lists on topics, preserve only facts, use professional language, and add no extraneous information
- **FR-005**: System MUST send the file content and appropriate system prompt to FoundationModels LLM framework for generation
- **FR-006**: System MUST output the summarized text to stdout
- **FR-007**: System MUST output errors to stderr with clear, actionable messages
- **FR-008**: System MUST reject unsupported file types with error: "Unsupported file type: [ext]. Supported types: .txt, .md, .markdown"
- **FR-009**: System MUST reject missing files with error: "File not found: [path]"
- **FR-010**: System MUST require `--file` argument and display error if missing: "Missing required argument: --file"
- **FR-011**: System MUST support `--help` or `-h` flag to display usage information
- **FR-012**: System MUST operate completely offline using local LLM inference (FoundationModels framework)
- **FR-013**: System MUST NOT make any external API calls or network requests
- **FR-014**: System MUST validate file size and reject files exceeding 1MB with error: "File exceeds 1MB limit"
- **FR-015**: System MUST detect empty files and output "No content to summarize" to stdout with exit code 0

### Key Entities

- **TextFile**: Represents input file containing text to be summarized (attributes: path, type [txt/md], content)
- **Summary**: Represents the output text generated by LLM (attributes: content, source_prompt_type [default/custom])
- **LLMPrompt**: Represents system instruction for LLM (attributes: content, is_default [true/false])

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Users can summarize a 5,000-word document (max 1MB) in under 30 seconds (including LLM generation time)
- **SC-002**: Default prompt produces summaries 25-30% of original text length while preserving key information (verified via test documents)
- **SC-003**: System handles files up to 1MB without memory issues or performance degradation; rejects files exceeding 1MB
- **SC-004**: 100% of error scenarios display actionable error messages (no crashes, no silent failures)
- **SC-005**: Tool operates completely offline—zero network calls detected during typical usage
- **SC-006**: Help message is displayed and clear enough that new users understand required/optional arguments without documentation
- **SC-007**: Default summarization prompt produces summaries with bullet points when appropriate (≥70% accuracy for list summarization in test cases)
- **SC-008**: Custom prompts are respected—summaries follow user-provided instructions (verified via mock LLM testing)
- **SC-009**: Empty files trigger "No content to summarize" message (not an error)

## Assumptions

- macOS 14.0+ environment available with FoundationModels framework
- Swift 6.0+ toolchain installed
- Input files are valid UTF-8 encoded text
- User has appropriate file system permissions to read files
- LLM models are pre-installed on the system or available via FoundationModels auto-download

## Out of Scope

- Batch processing multiple files in single command
- Output formatting options (JSON, HTML, etc.)—plain text only
- Streaming/chunking of very large files
- File upload via network
- GUI interface
- Integration with other tools or APIs
- Non-local LLM providers (e.g., OpenAI, Anthropic)
