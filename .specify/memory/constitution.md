# lemmeread-cli Constitution

## Core Principles

### I. Local-First & Offline-Only (with Documented Exceptions)
All processing, LLM inference, and text summarization happens locally on the user's machine using the macOS-native FoundationModels framework. **Default**: No network calls, no cloud dependencies, no internet required.

**Exception Process**: Features requiring external APIs (e.g., YouTube transcript download) must:
1. Document justification in feature spec (why local-only is infeasible)
2. Be explicitly listed below in "Approved External API Features"
3. Include fallback/offline behavior where possible
4. Minimize network dependency scope (e.g., only for optional features)

**Approved External API Features**:
- `002-video-download`: YouTube transcript API (core functionality; no local transcript source viable)

### II. Clean Architecture: Separated Concerns
The project maintains strict separation between CLI layer and business logic:
- **LemmereadCore**: Standalone library containing all business logic, testable in isolation
- **lemmeread-cli**: Thin CLI entry point for argument parsing and user interaction
- Business logic must never depend on CLI infrastructure; CLI can be swapped without affecting core logic

### III. Unit Tests Only—Business Logic Only (with Integration Exception)
Tests cover business logic exclusively, not integration, end-to-end, or UI layers. No external service mocks unless the service is part of core logic (e.g., LLMService protocol). Test focus:
- File type validation (FileHandler)
- Summarization logic (TextSummarizer)
- Core orchestration (CoreLogic)
- LLMService contract via mock implementation

**Exception**: Features with external dependencies (listed in Principle I) MAY include:
- Integration tests to validate subprocess/external API invocation
- CLI argument parsing tests (to ensure correct invocation of external services)
- End-to-end tests for happy-path scenarios

**Restriction**: All mocked external services must use protocol-based abstractions (see Principle IV). Integration tests must not depend on external service availability.

### IV. Protocol-Based Abstraction for External Dependencies
The LLMService is defined as a protocol, enabling:
- Mock implementations for testing without FoundationModels
- Future swap of LLM providers without core logic changes
- Testability of summarization logic independent of LLM availability

### V. Single Responsibility + Simplicity
Each module has one clear responsibility:
- **LLMService**: LLM text generation contract
- **TextSummarizer**: Summarization orchestration (default/custom prompts)
- **FileHandler**: File validation and reading
- **CoreLogic**: Orchestrates file reading → summarization
- **CLI (CLI.swift)**: Argument parsing, user I/O, error reporting
Start simple (YAGNI); avoid over-engineering.

## Technical Constraints

**Technology Stack**:
- Language: Swift 6.0+
- Platform: macOS 14.0+
- LLM Framework: FoundationModels (macOS built-in)
- Testing: Swift Testing framework (native Swift 5.9+)

**File Support**: `.txt`, `.md`, `.markdown` only. Unsupported formats rejected with clear error messages.

**Command-Line Interface**:
- Required argument: `--file` (path to text file)
- Optional argument: `--prompt` (custom system prompt)
- Default prompt: professional summarization with bullet points for lists
- Help: `--help` flag available
- Error output: stderr for errors, stdout for results

**Offline Guarantee**: No external API calls, no network dependencies, no cloud services. All operations use device-resident LLMs via FoundationModels.

## Development Workflow

1. **Feature Planning**: Documented in `/specs/[###-feature-name]/plan.md`
2. **Test-First Development**: Tests written before implementation; mock LLMService for testing
3. **Code Organization**: Business logic → LemmereadCore; CLI → lemmeread-cli executable
4. **Documentation**: README kept up-to-date with usage, architecture, testing instructions
5. **No Integration Tests**: Unit tests via Swift Testing framework; all external dependencies mocked

## Governance

**Constitution Compliance**: All PRs and code changes must adhere to these principles. Non-compliance blocks merge.

**Principle Enforcement**:
- Local-only constraint checked in code review (no network calls)
- Architecture separation verified via module dependencies
- Test coverage verified for business logic
- Protocol-based abstraction reviewed for flexibility

**Amendment Process**:
- Constitutional changes require documentation in commit message
- Version bump: MAJOR (principle removal/redefinition), MINOR (principle addition), PATCH (clarification)
- Last amended date updated in footer

**References**:
- Implementation Details: `IMPLEMENTATION.md`
- Quick Reference: `QUICKSTART.md`
- README: `README.md` (user-facing, kept up-to-date)

---

**Version**: 1.1.0 | **Ratified**: 2025-12-07 | **Last Amended**: 2025-12-07 (Principle I & III amendments for external API features)
