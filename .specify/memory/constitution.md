<!--
SYNC IMPACT REPORT: Constitution v1.1.0 → v2.0.0
Updated: 2025-12-07

VERSION CHANGE:
- Old: v1.1.0 (CLI-focused project constitution)
- New: v2.0.0 (MAJOR: Monorepo restructure with multi-platform support)
- Bump Rationale: Major architectural change from single CLI project to monorepo with REST API and iOS app; backward incompatible governance model

MODIFIED PRINCIPLES:
✓ Principle II: "Clean Architecture: Separated Concerns" → "Clean Architecture: Multi-Project Separation"
  - Added explicit monorepo structure (LemmereadCore, 2 CLIs, REST API, iOS app)
  - New separation rules for cross-project dependencies
  - Platform-agnostic core library requirement

ADDED SECTIONS/CONSTRAINTS:
✓ Project-Specific Technology (new)
  - REST API (Swift Hummingbird, macOS/Linux)
  - iOS App (iOS 15.0+, UIKit/SwiftUI, URLSession)
  - LLM routing: macOS uses FoundationModels; iOS uses REST API

✓ REST API Specification (new)
  - Base path, endpoints, versioning, authentication baseline

✓ Network Guarantee for iOS (new)
  - All LLM operations routed through REST API

✓ Development Workflow expansions (modified)
  - Cross-project feature coordination
  - Shared logic priority
  - Integration points documentation
  - REST API endpoint testing

TEMPLATE CONSISTENCY:
✓ .specify/templates/plan-template.md - Generic structure supports monorepo; no changes needed
✓ .specify/templates/spec-template.md - Generic structure supports any project type; no changes needed
✓ .specify/templates/tasks-template.md - Generic path conventions cover monorepo; no changes needed

DOCUMENTATION FOLLOW-UP:
⚠ README.md (existing) - Still CLI-focused; recommend update to introduce REST API and iOS app structure for complete picture
⚠ IMPLEMENTATION.md - Does not exist; may be referenced but not critical for v2.0.0
⚠ QUICKSTART.md - Does not exist; may be referenced but not critical for v2.0.0

NO DEFERRED ITEMS - All constitution elements defined concretely.
-->

# lemmeread Monorepo Constitution

## Core Principles

### I. Local-First & Offline-Only (with Documented Exceptions)
All processing, LLM inference, and text summarization happens locally on the user's device using platform-native LLM frameworks. **Default**: No network calls, no cloud dependencies, no internet required.

**Exception Process**: Features requiring external APIs (e.g., YouTube transcript download) must:
1. Document justification in feature spec (why local-only is infeasible)
2. Be explicitly listed below in "Approved External API Features"
3. Include fallback/offline behavior where possible
4. Minimize network dependency scope (e.g., only for optional features)

**Approved External API Features**:
- `002-video-download`: YouTube transcript API (core functionality; no local transcript source viable)

### II. Clean Architecture: Multi-Project Separation
The monorepo maintains strict separation of concerns across four independent projects:
- **LemmereadCore**: Shared business logic library for summarization, file handling, and LLM interaction (reused by CLI and iOS)
- **lemmeread-download-cli**: macOS CLI for YouTube transcript download via subprocess
- **lemmeread-summary-cli**: macOS CLI for text summarization
- **lemmeread-rest-api**: Swift Hummingbird REST API server for multi-platform access
- **lemmeread-ios**: Native iOS app consuming REST API

**Separation Rules**:
- Core business logic (LemmereadCore) must be platform-agnostic and testable independently
- CLI projects remain thin entry points (argument parsing, user I/O only)
- REST API encapsulates core logic via HTTP endpoints; client-specific concerns stay in API or iOS app
- iOS app communicates exclusively via REST API (no direct core library access)
- No project may depend on another project's platform-specific code (e.g., iOS UI in REST API)

### III. Unit Tests Only—Business Logic Only (with Integration Exception)
Tests cover business logic exclusively, not integration, end-to-end, or UI layers. No external service mocks unless the service is part of core logic (e.g., LLMService protocol). Test focus:
- File type validation (FileHandler)
- Summarization logic (TextSummarizer)
- Core orchestration (CoreLogic)
- LLMService contract via mock implementation

**Exception**: Features with external dependencies (listed in Principle I) MAY include:
- Integration tests to validate subprocess/external API invocation
- CLI argument parsing tests (to ensure correct invocation of external services)
- API endpoint tests (to validate REST contract and core logic integration)
- End-to-end tests for happy-path scenarios

**Restriction**: All mocked external services must use protocol-based abstractions (see Principle IV). Integration tests must not depend on external service availability.

### IV. Protocol-Based Abstraction for External Dependencies
External dependencies (LLMService, file I/O, external APIs) are defined as protocols, enabling:
- Mock implementations for testing without real frameworks
- Future swap of LLM providers or external API implementations
- Testability of logic independent of external availability
- Platform-agnostic core library reuse across CLI and iOS

### V. Single Responsibility + Simplicity
Each module has one clear responsibility:
- **LemmereadCore**: Business logic (summarization, file handling, LLM service contracts)
- **CLI projects**: Argument parsing, user I/O, process orchestration
- **REST API**: HTTP contract, request validation, response formatting
- **iOS app**: UI, user interaction, networking via API
Start simple (YAGNI); avoid over-engineering. Shared logic belongs in LemmereadCore.

## Technical Constraints

**Language & Core Framework**:
- Language: Swift 6.0+
- Core Testing: Swift Testing framework (native Swift 5.9+)
- Shared Logic: LemmereadCore library (platform-agnostic)

**Project-Specific Technology**:
- **CLI Projects**: macOS 14.0+; FoundationModels framework (macOS LLM); Process API for subprocesses
- **REST API**: Swift Hummingbird; HTTP/1.1 & HTTP/2 support; runs on macOS or Linux
- **iOS App**: iOS 15.0+; UIKit or SwiftUI; URLSession for HTTP communication

**LLM Processing**:
- **macOS (CLI & REST API)**: FoundationModels framework (local, device-resident)
- *docs: amend constitution to v2.0.0 (monorepo restructure with REST API + iOS)*iOS App**: Delegates LLM inference to REST API (calls remote Core Logic via HTTP)

**File Support**: `.txt`, `.md`, `.markdown` only. Unsupported formats rejected with clear error messages.

**CLI Interface Specification**:
- Required argument: `--file` (path to text file)
- Optional argument: `--prompt` (custom system prompt)
- Default prompt: professional summarization with bullet points for lists
- Help: `--help` flag available
- Error output: stderr for errors, stdout for results

**REST API Specification**:
- Base path: `/api/v1`
- Authentication: Optional (baseline: no auth for MVP)
- Endpoints: `/summarize` (POST), `/download-transcript` (POST)
- Response format: JSON; consistent error schema
- Versioning: URL-based (`/api/v1`, `/api/v2` for future versions)

**Offline Guarantee (macOS & CLI)**: No external API calls, no network dependencies, no cloud services for summarization. All operations use device-resident LLMs via FoundationModels. YouTube transcript download is the only approved external API call.

**Network Guarantee (iOS App)**: All LLM operations routed through REST API (no direct cloud LLM calls).

## Development Workflow

1. **Feature Planning**: Documented in `/specs/[###-feature-name]/plan.md`; cross-project features describe impact on affected projects (e.g., "Adds new endpoint to REST API; updates iOS app UI")
2. **Shared Logic First**: Core functionality implemented in LemmereadCore before CLI/API/iOS consumption
3. **Test-First Development**: Tests written before implementation; mock external dependencies (LLMService, file I/O)
4. **Code Organization**:
   - Business logic → LemmereadCore
   - macOS CLI utilities → lemmeread-download-cli, lemmeread-summary-cli
   - REST API routes & contracts → lemmeread-rest-api
   - iOS UI & user interaction → lemmeread-ios
5. **Integration Points**:
   - CLI projects call LemmereadCore directly
   - REST API wraps LemmereadCore logic and exposes endpoints
   - iOS app calls REST API endpoints (no direct LemmereadCore access)
6. **Documentation**: README (user-facing) and architecture docs kept up-to-date with multi-project structure
7. **Testing Strategy**:
   - Unit tests via Swift Testing; all external dependencies mocked
   - Integration tests for API endpoint contracts
   - CLI acceptance tests for argument parsing and subprocess invocation
   - No end-to-end tests without explicit feature requirement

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

**Version**: 2.0.0 | **Ratified**: 2025-12-07 | **Last Amended**: 2025-12-07 (Major restructure: monorepo architecture with REST API and iOS app)
