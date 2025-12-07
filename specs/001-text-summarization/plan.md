# Implementation Plan: Text Summarization with Local LLMs

**Branch**: `001-text-summarization` | **Date**: 2025-12-07 | **Spec**: [spec.md](spec.md)

## Summary

Build a Swift CLI tool that summarizes text files using local LLMs via macOS FoundationModels framework. Users provide a file path (`.txt`/`.md`) and optional custom prompt; system outputs concise summaries (25-30% of original length) to stdout, operating completely offline.

## Technical Context

**Language/Version**: Swift 6.0+  
**Primary Dependencies**: FoundationModels (macOS built-in framework)  
**Storage**: N/A (file I/O only, no persistence)  
**Testing**: Swift Testing framework (native Swift 5.9+)  
**Target Platform**: macOS 14.0+  
**Project Type**: Single executable CLI + core library  
**Performance Goals**: Summarize 5,000-word document in <30 seconds  
**Constraints**: 1MB file size limit, offline-only (zero network calls), business logic unit tests only  
**Scale/Scope**: MVP feature with 4 prioritized user stories, ~15 functional requirements

## Constitution Alignment

✅ **Local-First & Offline-Only**: Zero network calls, FoundationModels local inference only  
✅ **Clean Architecture**: ReadeoCore library (business logic) + CLI layer separation  
✅ **Unit Tests Only**: Mock LLMService, test business logic in isolation  
✅ **Protocol-Based Abstraction**: LLMService protocol enables testing and future flexibility  
✅ **Single Responsibility**: Each module has clear, focused purpose  

## Implementation Strategy

### MVP Scope (P1 Stories)
1. **US1**: Default prompt summarization (core feature)
2. **US3**: File validation and error handling
3. **US4**: Argument parsing and CLI interface

**Result**: Users can summarize text files with proper error handling and help messages.

### Phase 2 (P2 Stories)
1. **US2**: Custom prompt support

**Result**: Power users can provide domain-specific prompts.

## Dependency Graph

```
User Input (CLI args)
    ↓
Argument Parsing (main.swift) — CLI Layer
    ↓
File Validation (FileHandler) ┐
    ↓                          |
File Reading (FileHandler) ────┤ Business Logic (ReadeoCore)
    ↓                          |
Core Orchestration (CoreLogic) ┤
    ↓                          |
Text Summarization (TextSummarizer) ┤
    ↓                          |
LLM Service (LLMService) ------┘
    ↓
FoundationModels Framework (macOS)
    ↓
Output (stdout/stderr)
```

## Parallel Execution Opportunities

**Phase 1 - Setup (Sequential)**
- T001: Create package structure and targets
- T002: Set up Swift Testing framework

**Phase 2 - Foundation (Parallelizable)**
- T003 [P]: Define LLMService protocol
- T004 [P]: Create FileHandler module
- T005 [P]: Create TextSummarizer module
- (T003, T004, T005 have no inter-dependencies)

**Phase 3 - US1 Core (Sequential per dependency)**
- T006: Implement CoreLogic orchestration
- T007: Implement default prompt constant
- T008 [P]: Write unit tests for FileHandler
- T009 [P]: Write unit tests for TextSummarizer
- (T008, T009 can run in parallel)

**Phase 4 - US3 Error Handling (Sequential)**
- T010: Add file size validation
- T011: Add file type validation
- T012: Add empty file detection

**Phase 5 - US4 CLI Interface (Sequential)**
- T013: Implement argument parsing
- T014: Implement help message
- T015: Connect CLI to CoreLogic

**Phase 6 - US2 Custom Prompts (Sequential)**
- T016: Update TextSummarizer for custom prompts
- T017: Update CLI argument parsing
- T018: Write integration tests for custom prompts

**Phase 7 - Polish (Sequential)**
- T019: Update README with examples
- T020: Final integration testing
- T021: Code review and documentation

## Test Strategy

**Unit Tests Only** (per constitution):
- FileHandler: Type validation, empty file detection, size checks
- TextSummarizer: Default/custom prompt logic, prompt injection
- CoreLogic: File → summary orchestration flow
- LLMService: Mock implementation validation

**No Integration Tests**: File I/O is mocked, LLM is mocked, CLI is not tested.

## Success Criteria (from Spec)

- ✅ SC-001: <30 seconds for 5,000-word document
- ✅ SC-002: 25-30% text compression ratio
- ✅ SC-003: Handle up to 1MB; reject >1MB
- ✅ SC-004: 100% error coverage with actionable messages
- ✅ SC-005: Zero network calls (offline guarantee)
- ✅ SC-006: Help message clear for new users
- ✅ SC-007: ≥70% accuracy for bullet point lists
- ✅ SC-008: Custom prompts respected
- ✅ SC-009: Empty files show "No content to summarize"

## Recommended Task Organization

1. **Setup Phase**: Initialize project structure
2. **Foundation Phase**: Core abstractions (protocols, base modules)
3. **Feature Phases**: By user story (US1 → US3 → US4 → US2)
4. **Testing Phase**: Unit tests alongside implementation
5. **Integration Phase**: Connect all components
6. **Polish Phase**: Documentation, final testing

## Architecture Overview

```
readeo-cli/
├── Sources/
│   ├── readeo-cli/
│   │   └── main.swift ..................... CLI entry point
│   │       ├── Argument parsing
│   │       ├── Error handling (stderr)
│   │       └── Output formatting (stdout)
│   │
│   └── ReadeoCore/ ........................ Business Logic Library
│       ├── LLMService.swift .............. Protocol + mock impl
│       ├── FileHandler.swift ............. File validation & reading
│       ├── TextSummarizer.swift .......... Summarization logic
│       └── CoreLogic.swift ............... Main orchestration
│
└── Tests/
    └── ReadeoCoreTests/
        ├── FileHandlerTests.swift
        ├── TextSummarizerTests.swift
        ├── CoreLogicTests.swift
        └── LLMServiceTests.swift
```

## Notes

- Implementation can start immediately; specification is fully clarified
- Mock LLMService enables development without FoundationModels availability
- Each user story is independently implementable and testable
- Performance testing should focus on LLM generation time, not file I/O
- Consider creating example `.txt` and `.md` files for manual testing
