# Feature Specification: iOS Client App

**Feature Branch**: `004-ios-client-app`
**Created**: December 9, 2025
**Status**: Draft
**Input**: User description: "iOS client app that will talk to the REST API to add jobs to queue, see and manage jobs as well as transcript, with a dedicated transcript reader view. most importantly, it should expose a share sheet action so the video URL can be easily passed from external youtube app."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Share YouTube URL from External App (Priority: P1)

A user encounters a YouTube video in Safari, the YouTube app, or another external app and wants to summarize its content. They share the video URL to lemmeread via the native iOS share sheet, which adds a summarization job to the queue without leaving the external app.

**Why this priority**: This is the primary entry point for users to engage with the app and defines the core user journey. Share sheet integration is essential for a native iOS experience and user convenience. P1 because it's the most critical and unique iOS capability.

**Independent Test**: Can be fully tested by sharing a YouTube URL from Safari to lemmeread and verifying the job appears in the Jobs list within the app. Delivers immediate value: users can queue jobs with minimal friction.

**Acceptance Scenarios**:

1. **Given** user is viewing a YouTube video in Safari, **When** user selects "Share" and chooses lemmeread from the share sheet, **Then** the app opens and displays a confirmation that the job has been queued
2. **Given** user is in the lemmeread app after sharing a URL, **When** the share action completes, **Then** the Jobs list shows the new job with status "Pending" and a timestamp
3. **Given** user shares a valid YouTube URL, **When** the job is queued, **Then** the app does not require manual URL entry or form submission
4. **Given** user shares an invalid or non-YouTube URL, **When** the share action occurs, **Then** the app displays a clear error message explaining why the URL cannot be processed

---

### User Story 2 - View and Manage Jobs (Priority: P1)

A user opens the iOS app and sees a list of all queued and completed summarization jobs, including their status (pending, processing, completed, failed), progress, and timestamps. Users can delete jobs, retry failed jobs, and view details about each job.

**Why this priority**: Job management is core functionality and enables users to track their work. P1 because without visibility into jobs, users cannot monitor progress or understand app state.

**Independent Test**: Can be fully tested by manually queuing a job via share sheet, navigating to the Jobs list, observing the job with accurate status, and verifying deletion works. Delivers value: users know what's being processed and can take action.

**Acceptance Scenarios**:

1. **Given** the app has received at least one job via share sheet, **When** user opens the Jobs tab, **Then** the list displays all jobs with status, timestamp, and a concise URL or title identifier
2. **Given** user is viewing the Jobs list, **When** user swipes or taps a delete button on a job, **Then** the job is removed from the list and the UI confirms deletion
3. **Given** a job has completed successfully, **When** user views the Jobs list, **Then** the job shows status "Completed" with a timestamp indicating when it finished
4. **Given** a job has failed (e.g., network error, invalid URL), **When** user views the Jobs list, **Then** the job shows status "Failed" with a brief error message and a "Retry" action
5. **Given** user taps on a job in the list, **When** the job has a transcript or summary available, **Then** the app navigates to the transcript/summary view for that job

---

### User Story 3 - View and Read Transcripts (Priority: P1)

A user has a completed summarization job and opens a dedicated transcript reader view that displays the original transcript and the AI-generated summary side-by-side or in separate tabs. The reader is optimized for reading on a mobile device with appropriate font sizing, line spacing, and scrolling behavior.

**Why this priority**: The transcript/summary reader is the core value delivery mechanism. Users must be able to easily read and consume the results of their jobs. P1 because this is where users derive value from the app.

**Independent Test**: Can be fully tested by completing a job and opening the transcript reader to verify readability, font sizing, and layout. Delivers value: users can read and understand their summaries on an iOS device.

**Acceptance Scenarios**:

1. **Given** user has a completed job, **When** user taps on the job from the Jobs list, **Then** the app navigates to a dedicated reader view showing both the original transcript and the summary
2. **Given** user is in the transcript reader, **When** the content is displayed, **Then** font size is readable on an iPhone (minimum 14pt for body text) and adjusts for accessibility settings (Large Text)
3. **Given** user is reading a long transcript or summary, **When** user scrolls, **Then** the content scrolls smoothly without lag or layout shifting
4. **Given** the transcript and summary are displayed, **When** user switches between viewing the transcript and summary (e.g., via tabs or toggle), **Then** the view transitions without losing scroll position for each section
5. **Given** a transcript or summary is displayed, **When** user initiates a share action (e.g., Copy, Share to Notes), **Then** the content can be exported to external apps or clipboard

---

### User Story 4 - REST API Communication (Priority: P1)

The iOS app communicates with the lemmeread REST API running on macOS or a remote server to queue jobs, fetch job status, retrieve transcripts, and manage the user's job history. All network requests follow REST conventions and include appropriate error handling.

**Why this priority**: Without REST API integration, the app cannot function. This is a technical requirement that enables all user-facing features. P1 because it's a blocking dependency for all other features.

**Independent Test**: Can be tested by verifying API requests are made correctly when users interact with the share sheet and Jobs UI. Delivers value: app functions as a client to the existing REST API infrastructure.

**Acceptance Scenarios**:

1. **Given** user shares a YouTube URL via share sheet, **When** the app processes the share action, **Then** the app sends a POST request to `/api/v1/summarize` with the URL
2. **Given** user opens the Jobs list, **When** the view is displayed, **Then** the app fetches the current job list from `/api/v1/jobs`
3. **Given** a network error occurs (no internet, server down), **When** the app attempts an API call, **Then** the app displays a user-friendly error message and retries when connectivity is restored
4. **Given** user opens a completed job, **When** the transcript reader view is displayed, **Then** the app fetches the transcript from `/api/v1/transcripts/{id}` and displays it within 2 seconds
5. **Given** an API response includes a transcript or summary, **When** the data is received, **Then** the app correctly parses and displays the JSON response in the UI

---

### User Story 5 - Navigate Between Views (Priority: P2)

A user can navigate between key app sections: Jobs list, Job details/transcript reader, and Settings. Navigation is intuitive using standard iOS patterns (tab bar, navigation stack, or segmented control) and maintains app state appropriately.

**Why this priority**: Navigation is essential for usability but can be implemented after core features (share, jobs, reader) are functional. P2 because it supports the P1 features but is not itself a primary user value.

**Independent Test**: Can be fully tested by navigating between Jobs and transcript reader views and verifying state is maintained (e.g., job selection, scroll position).

**Acceptance Scenarios**:

1. **Given** user is in the transcript reader, **When** user taps a back button or uses gesture navigation, **Then** the app returns to the Jobs list
2. **Given** user is viewing the Jobs list, **When** user taps on a job, **Then** the app navigates to the transcript reader for that job
3. **Given** user has navigated multiple times between views, **When** user returns to a previously viewed job, **Then** the app maintains the previous scroll position and state

---

### User Story 6 - Display Job Status and Progress (Priority: P2)

As a job is processed on the backend, the iOS app periodically fetches status updates and displays them in the Jobs list and in the transcript reader view. Users can see whether a job is queued, downloading transcript, summarizing, completed, or failed.

**Why this priority**: Status visibility improves user experience by showing progress, but the basic job management (P1) can function with static status. P2 because it enhances but is not essential for MVP.

**Independent Test**: Can be fully tested by observing status updates in the Jobs list as a backend job progresses through stages. Delivers value: users understand what's happening with their jobs.

**Acceptance Scenarios**:

1. **Given** a job is queued, **When** the Jobs list is displayed, **Then** the job shows status "Pending"
2. **Given** a job is being processed on the backend, **When** the app refreshes the Jobs list, **Then** the job shows an updated status such as "Downloading Transcript" or "Summarizing"
3. **Given** a job is processing, **When** the Jobs list is displayed, **Then** the app refreshes job statuses every 5 seconds (user-configurable in Settings)
4. **Given** a job has completed, **When** the Jobs list is displayed, **Then** the job shows status "Completed" and a green indicator

---

### Edge Cases

- What happens when a user shares a URL that is not a valid YouTube link?
- How does the app handle network connectivity loss while fetching transcripts or summaries?
- What happens when the REST API server is unavailable or returns an error?
- How does the app behave when a job fails (e.g., transcript cannot be downloaded, summarization fails)?
- What happens if a user shares a YouTube URL but the video has no transcript available?
- How does the app handle very large transcripts or summaries that may exceed memory limits?
- What happens when a user attempts to access a job from another device via the same API?
- How does the app handle concurrent API requests if the user interacts rapidly with multiple jobs?

## Clarifications

### Session 2025-12-09

- Q: How do jobs transition between states? → A: Linear state machine: `Pending → Processing → Completed` (success path) or `Pending/Processing → Failed` (error path). Retry moves Failed jobs back to Pending.
- Q: What UI treatment for empty, loading, and offline states? → A: Empty state: "No jobs yet. Share a YouTube URL to get started" with icon. Loading state: spinner with "Fetching jobs..." or "Loading transcript...". Offline state: banner at top saying "Offline – Changes will sync when connected" with share sheet action disabled.
- Q: Should app auto-retry failed API requests or only on user action? → A: Manual retry only for MVP; user taps "Retry" button on failed job. No automatic retries. Simple, predictable, aligns with YAGNI principle.
- Q: How should app handle concurrent API requests? → A: Allow parallel API requests with max 3 concurrent limit. If user taps job while another loading, queue request. If user rapidly switches jobs, cancel previous transcript fetch and prioritize new one.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST accept YouTube video URLs via the native iOS share sheet from external apps
- **FR-002**: System MUST display a list of all queued and completed jobs with status, timestamp, and a URL/title identifier
- **FR-003**: Users MUST be able to delete jobs from the Jobs list
- **FR-004**: Users MUST be able to view a dedicated transcript reader that displays the original transcript and AI-generated summary
- **FR-005**: System MUST communicate with the REST API at `/api/v1/summarize` to queue jobs
- **FR-006**: System MUST fetch and display the list of jobs from the REST API at `/api/v1/jobs`
- **FR-007**: System MUST fetch transcript and summary data from the REST API and display it in the transcript reader
- **FR-008**: System MUST display clear error messages when API requests fail or invalid URLs are shared
- **FR-009**: Users MUST be able to share transcript or summary content to external apps (Notes, Mail, etc.)
- **FR-010**: System MUST periodically refresh job status from the REST API with a configurable interval (default: 5 seconds, user-adjustable range: 3-10 seconds) accessible via Settings
- **FR-011**: System MUST retry failed jobs when user taps a "Retry" button
- **FR-012**: System MUST support iOS 15.0 and later as per constitution
- **FR-013**: Users MUST be able to navigate between Jobs list and transcript reader views using standard iOS patterns
- **FR-014**: System MUST handle network errors gracefully and provide offline UI state
- **FR-015**: System MUST display an empty state message when the Jobs list is empty
- **FR-016**: System MUST display loading indicators (spinner with text) while fetching jobs or transcripts
- **FR-017**: System MUST display an offline banner at the top of the app when no network connection is available, and disable share sheet action in offline mode
- **FR-018**: System MUST provide a "Retry" button on failed jobs; retrying moves the job back to Pending state
- **FR-019**: System MUST display specific error messages for different failure types: network errors ("Check your connection"), API errors ("Server error, try again later"), and invalid URLs ("URL is not a valid YouTube link")
- **FR-020**: System MUST enforce a maximum of 3 concurrent API requests; if user taps a job while another is loading, queue the request; if user rapidly switches between jobs, cancel the previous transcript fetch and prioritize the new one

### Key Entities

- **Job**: Represents a queued or completed summarization task. Attributes include: ID (unique identifier), URL (YouTube video URL), status (see state machine below), created timestamp, completed timestamp, error message (if failed). **Job State Machine**: `Pending → Processing → Completed` (success) or `Pending/Processing → Failed` (error). Retry action moves Failed job back to Pending.
- **Transcript**: Represents the original video transcript. Attributes include: job ID (reference to Job), transcript text, word count
- **Summary**: Represents the AI-generated summary of the transcript. Attributes include: job ID (reference to Job), summary text, generation timestamp
- **User Session**: Represents the user's interaction with the app on a specific device. Tracks API connection, authentication state (if applicable), and preferences

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Users can share a YouTube URL via iOS share sheet and see it queued in the app within 3 seconds
- **SC-002**: The Jobs list displays at least 50 jobs without noticeable lag or performance degradation
- **SC-003**: Transcript and summary content loads and displays within 2 seconds of user opening a completed job
- **SC-004**: The app successfully handles network connectivity loss and displays a clear offline message; resumes operation when connectivity is restored
- **SC-005**: 95% of users can successfully share a YouTube URL via the share sheet on first attempt without assistance
- **SC-006**: Transcript reader maintains smooth scrolling performance on iPhone SE (smallest supported device) and iPad Pro (largest device)
- **SC-007**: Users successfully navigate between Jobs list and transcript reader views without app crashes or state loss

## Assumptions

- The REST API at `/api/v1/jobs`, `/api/v1/summarize`, and `/api/v1/transcripts/{id}` endpoints are fully functional and operational before iOS app implementation begins
- The REST API returns job status and transcript/summary data in JSON format as defined in the REST API specification
- Users have an internet connection for app to function (network requests to REST API require connectivity)
- The iOS app is deployed via TestFlight or App Store and does not require local configuration files
- API authentication is not required for MVP (baseline as per constitution); app calls endpoints without auth headers
- Users are willing to allow the app access to iOS share sheet without additional permissions beyond standard app installation

## Constraints

- **Platform**: iOS 15.0 and later (as per constitution)
- **Framework**: SwiftUI or UIKit (constitution allows either)
- **Network Communication**: URLSession (standard iOS HTTP library; as per constitution)
- **No Direct Core Logic Access**: App must not import or depend on LemmereadCore; all logic is accessed via REST API (as per constitution separation rules)
- **No Cloud LLM Calls**: App delegates all LLM inference to REST API (as per constitution network guarantee for iOS)
