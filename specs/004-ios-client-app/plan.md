# Implementation Plan: iOS Client App

**Branch**: `004-ios-client-app` | **Date**: December 9, 2025 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/004-ios-client-app/spec.md`

## Summary

Build a native iOS client app that provides a user-friendly interface for the lemmeread video summarization service. The app enables users to share YouTube video URLs via the iOS share sheet, queue summarization jobs to a remote REST API, view and manage their job queue, and read transcripts and summaries in a dedicated, optimized reader view.

**Key Technical Approach**:
- iOS app (iPhone/iPad, iOS 15.0+) using SwiftUI for modern, responsive UI
- Communicates exclusively via REST API to `/api/v1` endpoints
- URLSession for all network communication (no direct LemmereadCore dependencies per constitution Principle II)
- Share sheet extension to handle incoming YouTube URLs from external apps
- Local state management for jobs list and transcript reader
- Offline-aware with graceful error handling and offline UI states

## Technical Context

**Language/Version**: Swift 6.0+ (per constitution)
**Primary Dependencies**:
- SwiftUI (iOS 15.0+ standard framework)
- URLSession (iOS standard HTTP library)
- Share sheet extension (iOS standard)

**Storage**: URLCache for HTTP response caching; UserDefaults for polling interval preference; no persistent database (jobs fetched from API)
**Testing**: Swift Testing framework (native Swift 5.9+)
**Target Platform**: iOS 15.0 and later (iPhone, iPad)
**Project Type**: Mobile (native iOS app)
**Performance Goals**:
- Share sheet integration responds within 1s
- Jobs list displays 50+ jobs without lag
- Transcript loads and displays within 2s
- Smooth 60fps scrolling on iPhone SE and iPad Pro

**Constraints**:
- No network access to cloud LLMs (per constitution: iOS delegates to REST API)
- No direct dependency on LemmereadCore (per constitution Principle II)
- No authentication required for MVP (baseline per constitution REST API spec)
- Max 3 concurrent API requests; manual retry only (no auto-retry)
- Polling interval: 3-10 seconds (user-configurable in Settings, default 5s)

**Scale/Scope**:
- 6 user stories (4 P1, 2 P2)
- 20 functional requirements
- 4 key entities (Job, Transcript, Summary, User Session)
- Estimated UI flows: ~8-10 distinct screens/views
- Estimated code volume: 2,000-3,000 LOC for MVP

## Constitution Check

**Gate**: PASS with no violations
**Verification**:
- ✅ **Principle I (Local-First)**: App delegates all LLM operations to REST API; no cloud LLM calls from iOS client
- ✅ **Principle II (Clean Architecture)**: App communicates exclusively via REST API; no LemmereadCore imports; REST API encapsulates business logic
- ✅ **Principle III (Unit Tests Only)**: Unit tests for API integration, state management, URL parsing; no UI tests, no integration tests beyond API contract validation
- ✅ **Principle IV (Protocol-Based Abstraction)**: APIClient protocol for dependency injection; mock implementation for testing
- ✅ **Principle V (Single Responsibility)**: App handles UI, user interaction, networking via API; business logic remains in LemmereadCore/REST API

**Result**: No violations. Architecture aligns with monorepo governance.

## Project Structure

### Documentation (this feature)

```text
specs/004-ios-client-app/
├── spec.md              # Feature specification ✓ (complete)
├── plan.md              # This file (implementation roadmap)
├── data-model.md        # Data structures and API contracts (to be created)
├── research.md          # Technical research and decisions (to be created)
├── quickstart.md        # Quick reference for developers (to be created)
├── contracts/           # REST API endpoint contracts (to be created)
│   ├── POST-api-v1-summarize.md
│   ├── GET-api-v1-jobs.md
│   ├── GET-api-v1-transcripts-id.md
│   └── DELETE-api-v1-jobs-id.md
└── checklists/
    └── requirements.md  # Quality checklist ✓ (complete)
```

### Source Code (repository root)

**Structure Decision**: iOS native app with monorepo integration

```text
Sources/
├── Lemmeread-iOS/              # iOS app project (main)
│   ├── Lemmeread_iOSApp.swift  # App entry point & root view
│   ├── ContentView.swift        # Main tab-based navigation
│   ├── Views/
│   │   ├── JobsListView.swift       # Jobs list (P1)
│   │   ├── JobDetailView.swift      # Job details & transcript reader (P1)
│   │   ├── TranscriptReaderView.swift # Dedicated reader (P1)
│   │   ├── SettingsView.swift       # Settings for polling interval (P2)
│   │   └── OfflineBannerView.swift  # Offline state indicator
│   ├── Models/
│   │   ├── Job.swift           # Job data model (mirrors REST API response)
│   │   ├── Transcript.swift    # Transcript data model
│   │   ├── Summary.swift       # Summary data model
│   │   └── APIError.swift      # Error types for API failures
│   ├── Services/
│   │   ├── APIClient.swift     # Protocol + URLSession implementation
│   │   ├── JobService.swift    # Job fetching and management
│   │   ├── NetworkMonitor.swift # Reachability for offline detection
│   │   ├── ShareSheetHandler.swift # Share sheet extension handling
│   │   └── TranscriptService.swift # Transcript fetching
│   ├── ViewModels/
│   │   ├── JobsListViewModel.swift  # Jobs list state management
│   │   ├── JobDetailViewModel.swift # Job details & reader state
│   │   ├── SettingsViewModel.swift  # Settings state
│   │   └── AppViewModel.swift       # Root app state (offline, auth)
│   └── Utilities/
│       ├── Constants.swift     # API base URL, polling intervals, etc.
│       ├── URLExtensions.swift # YouTube URL validation & parsing
│       └── DateFormatters.swift # Consistent date formatting
│
├── Lemmeread-iOS.xcodeproj/
│   ├── project.pbxproj         # Xcode project configuration
│   └── project.xcworkspace/
│       └── contents.xcworkspace # Workspace (CocoaPods, SPM if needed)
│
└── Lemmeread-iOSTests/         # Unit tests
    ├── APIClientTests.swift         # Mock API client, request/response validation
    ├── JobServiceTests.swift        # Job fetching & state transitions
    ├── JobsListViewModelTests.swift # Jobs list logic (filtering, sorting)
    ├── ShareSheetHandlerTests.swift # URL extraction & validation
    ├── TranscriptServiceTests.swift # Transcript fetching
    ├── URLExtensionTests.swift      # YouTube URL validation
    └── Mocks/
        ├── MockAPIClient.swift      # Mock APIClient for testing
        └── MockNetworkMonitor.swift # Mock reachability
```

**Key Architectural Decisions**:
1. **SwiftUI + MVVM**: Modern reactive UI framework with view model layer for state management
2. **URLSession + async/await**: Standard Apple networking with async/await for clean concurrency
3. **Protocol-based APIClient**: Enables easy testing with mock implementations
4. **Local state in ViewModels**: No Core Data; all persistent state fetched from API on app launch
5. **Share sheet via App Intent**: iOS 16+ App Intent framework for share sheet extension (backwards compatible with share activities for iOS 15)

## Phases & Milestones

### Phase 1: Foundation (Platform Integration & API Setup)
- Research: REST API contract validation, share sheet implementation patterns, networking best practices
- Data Models: Define Swift models matching API responses
- APIClient protocol & implementation: URLSession wrapper with error handling
- NetworkMonitor: Detect offline state

**Deliverables**:
- `data-model.md` with API contracts
- `research.md` with share sheet & networking decisions
- `contracts/` directory with endpoint specifications
- `quickstart.md` with dev environment setup

### Phase 2: Core Features (P1 User Stories)
**US1: Share Sheet Integration**
- Share sheet handler to extract YouTube URLs from incoming actions
- URLSession POST to `/api/v1/summarize`
- Queue job locally and sync to API

**US2: Jobs List View**
- Fetch `/api/v1/jobs` and display list
- Job deletion via API
- Job status indicators
- Empty state when no jobs

**US3: Transcript Reader**
- Fetch `/api/v1/transcripts/{id}` and `/api/v1/jobs/{id}` for summary
- Display transcript and summary side-by-side or tabs
- Share action for export

**US4: REST API Communication**
- All API requests through APIClient
- Retry on network failure (manual via Retry button)
- Error message display for different failure types

**Deliverables**:
- `tasks.md` generated by `/speckit.tasks`
- Main app screens (JobsList, JobDetail, Reader)
- APIClient implementation with all required endpoints
- Unit tests for all services

### Phase 3: Enhancement (P2 User Stories)
**US5: Navigation**
- Tab bar or navigation stack for Jobs, Settings, (optional About)
- State preservation during navigation

**US6: Job Status & Polling**
- Periodic fetch of job status from API (configurable 3-10s, default 5s)
- Settings view for polling interval preference
- Loading indicators during fetch

**Deliverables**:
- Navigation implementation
- Settings view with polling controls
- Status polling logic

### Phase 4: Offline & Error Handling
- Offline banner when no network
- Disable share sheet in offline mode
- Graceful error messages
- Retry button on failed jobs

**Deliverables**:
- Offline state indicator
- Error handling tests
- Edge case validation

### Phase 5: Polish & Optimization
- Performance optimization (list virtualization if needed)
- Accessibility (VoiceOver, Dynamic Type support)
- UI/UX refinement
- App icon & launch screen

**Deliverables**:
- Accessibility audit
- Performance metrics vs. success criteria
- App Store metadata

## API Contract Summary

The iOS app will call the following REST API endpoints (defined in `contracts/`):

| Endpoint | Method | Purpose | P1/P2 |
|----------|--------|---------|-------|
| `/api/v1/summarize` | POST | Queue new summarization job | P1 |
| `/api/v1/jobs` | GET | Fetch all jobs | P1 |
| `/api/v1/jobs/{id}` | GET | Fetch single job details | P1 |
| `/api/v1/jobs/{id}` | DELETE | Delete a job | P1 |
| `/api/v1/transcripts/{id}` | GET | Fetch transcript for a job | P1 |
| (Future) `/api/v1/jobs/{id}/retry` | POST | Retry failed job (optional, can implement via state change) | P2 |

**Base URL**: Configurable in Constants.swift, default assumes localhost:8080 for development, production URL for release

## Risk & Mitigation

| Risk | Impact | Mitigation |
|------|--------|-----------|
| REST API unstable/missing endpoints | High | Phase 1 research validates all contracts; mock API server for dev |
| Network failures on unreliable connections | Medium | Offline banner, manual retry, graceful error messages |
| Share sheet not working on iOS 15 | Medium | Use UIActivityViewController as fallback for iOS 15 |
| Concurrent request overload | Low | Max 3 concurrent limit; request queuing |
| Large transcript memory issues | Low | Pagination or truncation for very large transcripts (P3 feature) |

## Success Criteria Alignment

| Success Criterion | Implementation Phase | How Validated |
|-------------------|---------------------|---------------|
| SC-001: Share within 3s | Phase 2 | Performance testing with share sheet |
| SC-002: 50 jobs without lag | Phase 2, Phase 5 | Load test with mock data |
| SC-003: Transcript loads in 2s | Phase 2 | Network timing instrumentation |
| SC-004: Offline handling | Phase 4 | Network simulation testing |
| SC-005: 95% share success rate | Phase 5 | User acceptance testing |
| SC-006: Smooth scrolling on all devices | Phase 2, Phase 5 | Device testing (SE, Pro) |
| SC-007: No crashes during navigation | Phase 5 | Crash reporting, regression testing |

## Next Steps

1. **Run `/speckit.tasks`** to generate detailed implementation tasks breakdown
2. **Create `research.md`** documenting share sheet patterns, network best practices, and technology choices
3. **Create `data-model.md`** with Swift model definitions and API contract details
4. **Create `quickstart.md`** with developer onboarding instructions
5. **Create `contracts/`** directory with endpoint specifications
6. **Begin Phase 1** with APIClient implementation and model definitions
