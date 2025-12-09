# Implementation Tasks: iOS Client App

**Feature**: `004-ios-client-app`
**Branch**: `004-ios-client-app`
**Date**: December 9, 2025
**Plan**: [plan.md](plan.md) | **Spec**: [spec.md](spec.md)

## Overview

This document breaks down the feature specification and implementation plan into granular, testable tasks organized by user story and phase. Each task is independently completable and includes acceptance criteria aligned with the specification.

**Total Task Count**: 45 tasks
**Parallel Execution Opportunities**: Multiple story phases can be worked in parallel; within each phase, independent file creation tasks can be parallelized.

---

## Phase 1: Setup & Foundation

### Project Initialization

- [x] T001 Create Lemmeread-iOS app project structure in `Sources/Lemmeread-iOS/` with SwiftUI template
- [x] T002 [P] Create Lemmeread-iOSTests test target with Swift Testing framework in `Tests/Lemmeread-iOSTests/`
- [x] T003 Update `Package.swift` to define iOS app target and test target dependencies
- [x] T004 Create `.specify/docs/004-ios-client-app/data-model.md` documenting all Swift models matching API responses
- [x] T005 [P] Create `.specify/docs/004-ios-client-app/research.md` documenting share sheet patterns, network architecture, and technology choices
- [x] T006 [P] Create `.specify/docs/004-ios-client-app/quickstart.md` with developer environment setup instructions
- [x] T007 [P] Create `specs/004-ios-client-app/contracts/` directory with API endpoint specifications (4 files minimum)

### Models & Data Types

- [x] T008 [P] Create `Sources/Lemmeread-iOS/Models/Job.swift` with Job model (ID, URL, status, timestamps, error message)
- [x] T009 [P] Create `Sources/Lemmeread-iOS/Models/Transcript.swift` with transcript model (job ID, text, word count)
- [x] T010 [P] Create `Sources/Lemmeread-iOS/Models/Summary.swift` with summary model (job ID, text, timestamp)
- [x] T011 [P] Create `Sources/Lemmeread-iOS/Models/APIError.swift` with error types (NetworkError, APIError, InvalidURL)

### Utilities & Configuration

- [x] T012 [P] Create `Sources/Lemmeread-iOS/Utilities/Constants.swift` with API base URL, endpoints, default polling interval
- [x] T013 [P] Create `Sources/Lemmeread-iOS/Utilities/URLExtensions.swift` with YouTube URL validation and ID extraction
- [x] T014 [P] Create `Sources/Lemmeread-iOS/Utilities/DateFormatters.swift` with consistent date formatting utilities

### Networking Foundation

- [x] T015 Create `Sources/Lemmeread-iOS/Services/APIClient.swift` protocol defining network operations (GET, POST, DELETE) with async/await
- [x] T016 Create `Sources/Lemmeread-iOS/Services/APIClient+URLSession.swift` implementing APIClient protocol using URLSession with error handling
- [x] T017 Create `Tests/Lemmeread-iOSTests/Mocks/MockAPIClient.swift` for testing without real network calls
- [x] T018 Create `Sources/Lemmeread-iOS/Services/NetworkMonitor.swift` to detect offline state using NWPathMonitor
- [x] T019 [P] Create `Tests/Lemmeread-iOSTests/APIClientTests.swift` with unit tests for APIClient (request formatting, response parsing, error cases)

---

## Phase 2: Core Features (P1 User Stories)

### US1: Share YouTube URL from External App (P1)

- [x] T020 [US1] Create `Sources/Lemmeread-iOS/Services/ShareSheetHandler.swift` to extract YouTube URL from incoming share action
- [x] T021 [US1] Implement share intent handler in `Lemmeread_iOSApp.swift` to process incoming URLs via UIActivityViewController (iOS 15) and App Intent (iOS 16+)
- [x] T022 [US1] Create `Tests/Lemmeread-iOSTests/ShareSheetHandlerTests.swift` with tests for URL extraction, validation, and edge cases (non-YouTube URLs, invalid formats)
- [x] T023 [US1] Implement POST to `/api/v1/summarize` in APIClient with request body (URL) and response handling
- [x] T024 [US1] Create `Tests/Lemmeread-iOSTests/URLExtensionTests.swift` with tests for YouTube URL validation

**US1 Test Criteria**: Share sheet receives YouTube URL → URLSession POST to `/api/v1/summarize` succeeds → Job appears in Jobs list with status "Pending"

---

### US2: View and Manage Jobs (P1)

- [x] T025 [US2] Create `Sources/Lemmeread-iOS/Services/JobService.swift` with methods to fetch all jobs, fetch single job, delete job from `/api/v1/jobs`
- [x] T026 [US2] Create `Sources/Lemmeread-iOS/ViewModels/JobsListViewModel.swift` with job list state, sorting, filtering, and delete logic
- [x] T027 [US2] Create `Sources/Lemmeread-iOS/Views/JobsListView.swift` SwiftUI view displaying list of jobs with status, timestamp, and action buttons
- [x] T028 [US2] Implement empty state in JobsListView ("No jobs yet. Share a YouTube URL to get started") when jobs list is empty
- [x] T029 [US2] Implement loading state in JobsListView (spinner with "Fetching jobs...") while jobs are being fetched
- [x] T030 [US2] Implement job deletion: swipe-to-delete or delete button calls `DELETE /api/v1/jobs/{id}` and removes job from list
- [x] T031 [US2] Create `Tests/Lemmeread-iOSTests/JobServiceTests.swift` testing job fetching, deletion, state transitions
- [x] T032 [US2] Create `Tests/Lemmeread-iOSTests/JobsListViewModelTests.swift` testing list state management, filtering, deletion

**US2 Test Criteria**: App fetches jobs from API → Jobs list displays all jobs with status and timestamp → Delete action removes job from list and from API

---

### US3: View and Read Transcripts (P1)

- [x] T033 [US3] Create `Sources/Lemmeread-iOS/Services/TranscriptService.swift` with method to fetch transcript from `/api/v1/transcripts/{id}`
- [x] T034 [US3] Create `Sources/Lemmeread-iOS/ViewModels/JobDetailViewModel.swift` managing transcript and summary state, loading, error handling
- [x] T035 [US3] Create `Sources/Lemmeread-iOS/Views/JobDetailView.swift` showing job details and navigating to transcript reader
- [x] T036 [US3] Create `Sources/Lemmeread-iOS/Views/TranscriptReaderView.swift` SwiftUI view with tabbed/segmented control switching between transcript and summary
- [x] T037 [US3] Implement readable font sizes in TranscriptReaderView (minimum 14pt body text, responsive to Dynamic Type accessibility settings)
- [x] T038 [US3] Implement smooth scrolling in transcript reader without lag or layout shifts
- [x] T039 [US3] Implement share action in TranscriptReaderView to export transcript/summary to Notes, Mail, or copy to clipboard
- [x] T040 [US3] Create `Tests/Lemmeread-iOSTests/TranscriptServiceTests.swift` testing transcript fetching and error handling
- [x] T041 [US3] Create `Tests/Lemmeread-iOSTests/JobDetailViewModelTests.swift` testing state management, transcript loading

**US3 Test Criteria**: User taps job in Jobs list → JobDetailView loads → User taps "Read" → TranscriptReaderView displays transcript and summary within 2 seconds → Scrolling is smooth → Share action exports content

---

### US4: REST API Communication (P1)

- [ ] T042 [US4] Implement all required endpoints in APIClient: POST `/api/v1/summarize`, GET `/api/v1/jobs`, GET `/api/v1/jobs/{id}`, DELETE `/api/v1/jobs/{id}`, GET `/api/v1/transcripts/{id}`
- [ ] T043 [US4] Implement error handling for network failures (no internet, timeout) with user-friendly messages ("Check your connection")
- [ ] T044 [US4] Implement error handling for API errors (5xx responses) with user message ("Server error, try again later")
- [ ] T045 [US4] Implement error handling for invalid URL errors (non-YouTube URLs) with user message ("URL is not a valid YouTube link")
- [ ] T046 [US4] Implement HTTP status code validation and JSON response parsing with proper error messages
- [ ] T047 [US4] Create integration test validating API request/response format matches contracts in `specs/004-ios-client-app/contracts/`
- [ ] T048 [US4] Create `Tests/Lemmeread-iOSTests/Mocks/` with mock JSON responses for all API endpoints for offline testing

**US4 Test Criteria**: Mock API client used in all tests → Real API client can be swapped in → All endpoints accessible and return expected JSON format

---

## Phase 3: Enhancement (P2 User Stories)

### US5: Navigate Between Views (P2)

- [ ] T049 [US5] Create `Sources/Lemmeread-iOS/ContentView.swift` with tab bar navigation (Jobs tab, Settings tab)
- [ ] T050 [US5] Implement navigation stack: Jobs list → Job detail → Transcript reader with back button
- [ ] T051 [US5] Create `Sources/Lemmeread-iOS/Views/SettingsView.swift` for polling interval configuration
- [ ] T052 [US5] Implement state preservation: maintain scroll position and selected job when navigating back

**US5 Test Criteria**: User navigates Jobs → Detail → Reader → back to Jobs → scroll position maintained

---

### US6: Display Job Status and Progress (P2)

- [ ] T053 [US6] Implement periodic job status polling in `JobsListViewModel` with configurable interval (default 5s, range 3-10s)
- [ ] T054 [US6] Create `Sources/Lemmeread-iOS/Services/PollingService.swift` to manage periodic refresh with timer management and lifecycle
- [ ] T055 [US6] Update JobsListView to refresh job statuses every polling interval when app is in foreground
- [ ] T056 [US6] Display job status visually (Pending, Processing, Completed, Failed) with appropriate indicators
- [ ] T057 [US6] Update `SettingsViewModel.swift` to manage polling interval preference stored in UserDefaults
- [ ] T058 [US6] Create `Tests/Lemmeread-iOSTests/PollingServiceTests.swift` testing timer behavior and refresh cycles

**US6 Test Criteria**: Jobs list refreshes status every 5 seconds when app open → User can adjust interval in Settings → Status updates display in real-time

---

## Phase 4: Offline & Error Handling

### Offline State & Error Recovery

- [ ] T059 Create `Sources/Lemmeread-iOS/Views/OfflineBannerView.swift` showing offline state at top of app when no network
- [ ] T060 Implement offline detection via NetworkMonitor in AppViewModel, display banner when offline
- [ ] T061 Disable share sheet action when offline; show toast message explaining requirement
- [ ] T062 Implement "Retry" button on failed jobs that moves job back to Pending state via retry API call or local state reset
- [ ] T063 Create `Sources/Lemmeread-iOS/ViewModels/AppViewModel.swift` managing global app state (online/offline, error notifications)
- [ ] T064 Create error recovery flow: transient errors (network) show retry option; permanent errors (invalid URL) show clear explanation

**Phase 4 Test Criteria**: App detects offline state → Banner appears → Share disabled → User can retry failed jobs → Network restored → App resumes normal operation

---

## Phase 5: Polish & Optimization

### Accessibility & Performance

- [ ] T065 [P] Implement Dynamic Type support: test with all accessibility text size settings
- [ ] T066 [P] Add VoiceOver labels and hints to all interactive UI elements
- [ ] T067 [P] Test scrolling performance with 50+ jobs in list; optimize if needed (virtualization, pagination)
- [ ] T068 [P] Measure and validate success criteria: share sheet within 3s, transcript load within 2s, smooth scrolling on iPhone SE and iPad Pro
- [ ] T069 [P] Create app icon and launch screen assets

### Testing & Quality Assurance

- [ ] T070 [P] Create comprehensive unit test suite covering >80% of business logic (APIClient, Services, ViewModels)
- [ ] T071 [P] Run full test suite and fix any failures
- [ ] T072 [P] Perform manual testing on physical devices (iPhone, iPad) and simulators
- [ ] T073 [P] Test edge cases: rapid job switching, network interruptions, very large transcripts, invalid URLs
- [ ] T074 [P] Validate against success criteria: all 7 measurable outcomes confirmed

### Documentation

- [ ] T075 [P] Update README.md to include iOS app overview and build/run instructions
- [ ] T076 [P] Create architecture documentation explaining APIClient protocol, ViewModel pattern, networking flow
- [ ] T077 [P] Document API contracts in `specs/004-ios-client-app/contracts/` with request/response examples

---

## Task Dependency Graph

```
Phase 1 (Foundation) [BLOCKING]
  ├─→ T001-T007: Project setup & documentation
  ├─→ T008-T014: Models, utilities, configuration
  └─→ T015-T019: APIClient & networking
          │
          ↓
Phase 2 (P1 Features) [CAN PARALLELIZE]
  ├─→ US1: T020-T024 (Share sheet, URLSession POST)
  ├─→ US2: T025-T032 (Jobs list, management)
  ├─→ US3: T033-T041 (Transcript reader)
  └─→ US4: T042-T048 (API communication)
          │
          ↓
Phase 3 (P2 Features) [CAN PARALLELIZE]
  ├─→ US5: T049-T052 (Navigation)
  └─→ US6: T053-T058 (Status polling)
          │
          ↓
Phase 4 (Offline & Errors) [SEQUENTIAL]
  └─→ T059-T064 (Offline detection, error recovery)
          │
          ↓
Phase 5 (Polish) [CAN PARALLELIZE]
  ├─→ Accessibility: T065-T066
  ├─→ Performance: T067-T068
  ├─→ Testing: T070-T074
  └─→ Documentation: T075-T077
```

---

## Parallel Execution Examples

### Example 1: Phase 2 - Multiple Developers

**Developer A: US1 (Share Sheet)**
- T020, T021, T022, T023, T024 (share sheet integration)

**Developer B: US2 (Jobs List)**
- T025, T026, T027, T028, T029, T030, T031, T032 (jobs management)

**Developer C: US3 (Transcript Reader)**
- T033, T034, T035, T036, T037, T038, T039, T040, T041 (reader view)

**Developer D: US4 (API)**
- T042, T043, T044, T045, T046, T047, T048 (all API endpoints)

All can work in parallel provided Phase 1 (T001-T019) is complete.

### Example 2: Phase 1 - Model Creation (Day 1)

Run in parallel:
- T008, T009, T010, T011 (all models)
- T012, T013, T014 (all utilities)
- T004, T005, T006, T007 (documentation)

Then sequential:
- T015, T016, T017, T018, T019 (APIClient depends on models and constants)

---

## Acceptance Criteria by Phase

### Phase 1 Completion
- ✅ Project structure created with source and test targets
- ✅ All models compile without errors
- ✅ APIClient protocol defined and URLSession implementation created
- ✅ NetworkMonitor detects online/offline state
- ✅ All constants and utilities in place
- ✅ Documentation files created with technical details

### Phase 2 Completion
- ✅ Share sheet integrates and routes to `/api/v1/summarize`
- ✅ Jobs list fetches from `/api/v1/jobs` and displays jobs
- ✅ Job deletion works via API
- ✅ Transcript reader loads and displays content within 2s
- ✅ All error cases handled with user-friendly messages
- ✅ Unit tests for all services pass
- ✅ MVP is functional and testable

### Phase 3 Completion
- ✅ Tab navigation implemented
- ✅ Job status refreshes every 5s
- ✅ Polling interval configurable in Settings

### Phase 4 Completion
- ✅ Offline banner displayed when no network
- ✅ Share sheet disabled when offline
- ✅ Retry button works on failed jobs
- ✅ Error recovery flows tested

### Phase 5 Completion
- ✅ Accessibility audit passed (Dynamic Type, VoiceOver)
- ✅ Performance targets met (3s share, 2s transcript load, 60fps scrolling)
- ✅ All 7 success criteria validated
- ✅ Manual testing on devices passed
- ✅ Documentation complete

---

## MVP Scope (Phase 2 Completion)

**Minimum Viable Product**:
- Share YouTube URL via share sheet → API POST → Job queued
- View jobs list with status and timestamps
- Delete jobs
- View transcript and summary in reader view
- All error messages and basic offline detection
- Manual retry on failed jobs

**NOT in MVP** (Phase 3+):
- Automatic status polling (manual refresh button in P1, auto-polling in P2)
- Configurable polling interval
- Settings view (P2)
- Accessibility polish (P5)
- Performance optimization (P5)

---

## Estimated Task Sizes

| Phase | Task Count | Estimated LOC | Estimated Duration |
|-------|-----------|----------------|-------------------|
| Phase 1 | 19 | 800-1000 | 3-4 days |
| Phase 2 | 23 | 1500-2000 | 5-7 days |
| Phase 3 | 10 | 400-500 | 2-3 days |
| Phase 4 | 6 | 200-300 | 1-2 days |
| Phase 5 | 13 | 300-400 | 2-3 days |
| **Total** | **71** | **3200-4200** | **13-19 days** |

---

## Implementation Notes

1. **Share Sheet Testing**: Cannot fully test share sheet in simulator; requires physical device or special test configuration
2. **Networking**: Use URLSession directly (no Alamofire/networking libraries per YAGNI); can add if performance becomes issue
3. **State Management**: No Core Data or external state management library for MVP; ViewModels hold state; if complexity grows, consider Redux-like pattern
4. **Testing**: Mock APIClient allows all tests to run offline; mock JSON responses defined in Phase 1
5. **API Contract Validation**: Create mock server or use mock responses to ensure contracts match before connecting to real API
