# Research & Technical Decisions: iOS Client App

**Feature**: `004-ios-client-app`
**Date**: December 9, 2025
**Status**: Complete

## Research Summary

This document captures technical research, design decisions, and justification for architectural choices made during iOS app development planning.

---

## 1. Share Sheet Integration: iOS 15 Compatibility & Modern Patterns

### Decision
**Use UIActivityViewController for iOS 15 fallback; use App Intent (iOS 16+) for modern share sheet integration.**

### Research

#### Option A: UIActivityViewController (iOS 13+)
- **Pros**: Works on iOS 15; standard pattern; user-familiar
- **Cons**: Older API; less integrated with system share sheet; requires custom activity class
- **Example**: User selects lemmeread from "More..." menu in share sheet

#### Option B: App Intent + AppIntent protocol (iOS 16+)
- **Pros**: Native system integration; discoverable by iOS; modern pattern; can set custom icon
- **Cons**: iOS 16+ only; requires implementing AppIntent protocol; deprecates UIActivity eventually
- **Example**: lemmeread appears directly in share sheet without "More..." submenu

#### Option C: Universal Links (Deep Links)
- **Pros**: Can receive URLs from Safari address bar
- **Cons**: Requires web server configuration; less discoverable; not ideal for app distribution
- **Not Recommended**: Only useful if distributing web-based lemmeread, not native app

### Chosen Implementation
**App Intent (iOS 16+) with UIActivityViewController fallback for iOS 15.**

```swift
// iOS 16+ App Intent (preferred)
import AppIntents

struct ShareLemmereadIntent: AppIntent {
    static var title: LocalizedStringResource = "Summarize with Lemmeread"

    @Parameter(title: "URL")
    var url: URL

    func perform() async throws -> some IntentResult {
        // Extract YouTube URL, send to API
        return .result()
    }
}

// iOS 15 Fallback (AppDelegate scene method)
func scene(_ scene: UIScene, openURL url: URL, options: UIScene.OpenExternalURLOptions = [:]) {
    if let youtubeURL = extractYouTubeURL(from: url) {
        appViewModel.queueJob(url: youtubeURL)
    }
}
```

### Rationale
- **Principle V (Simplicity)**: YAGNI approach; start with iOS 15 fallback, add App Intent for polish
- **User Experience**: Modern iOS 16+ users get native integration; iOS 15 users get standard activity flow
- **Future-Proof**: App Intent is the direction Apple is moving; prepares codebase for future iOS versions

---

## 2. Networking Architecture: URLSession vs. Third-Party Libraries

### Decision
**Use URLSession with async/await (native Apple); no Alamofire or third-party networking libraries.**

### Research

#### Option A: URLSession + async/await (iOS 13+ concurrency)
- **Pros**: Native framework; no external dependencies; async/await syntax is clean; full control
- **Cons**: More verbose setup initially; error handling is manual
- **Example**: `let (data, response) = try await URLSession.shared.data(from: url)`

#### Option B: Alamofire (popular third-party)
- **Pros**: Reduces boilerplate; chainable request building; automatic retry/backoff
- **Cons**: External dependency; adds 60KB+ to bundle; overkill for MVP with 5 endpoints
- **Not Recommended**: Violates Principle V (Simplicity); Alamofire features (auto-retry) not needed for manual-retry-only MVP

#### Option C: Combine (Apple's reactive framework)
- **Pros**: Reactive paradigm; good for complex flows
- **Cons**: Steeper learning curve; overkill for linear request/response pattern
- **Not Recommended**: MVVM with ViewModels is simpler

### Chosen Implementation
**URLSession with async/await.**

```swift
protocol APIClient {
    func get<T: Decodable>(_ endpoint: String) async throws -> T
    func post<T: Decodable>(_ endpoint: String, body: Encodable) async throws -> T
    func delete(_ endpoint: String) async throws -> Void
}

class URLSessionAPIClient: APIClient {
    func get<T: Decodable>(_ endpoint: String) async throws -> T {
        let url = URL(string: Constants.apiBaseURL + endpoint)!
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse else { throw APIError.unknown("Invalid response") }
        guard httpResponse.statusCode == 200 else { throw APIError.serverError(httpResponse.statusCode, "Failed") }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
```

### Rationale
- **Constitution Principle V (Simplicity)**: Minimal dependencies; async/await is Swift standard
- **Performance**: No external framework overhead; direct OS API
- **Testability**: Protocol abstraction allows easy mocking without libraries

---

## 3. State Management: MVVM with ViewModels vs. Redux/MVI

### Decision
**MVVM pattern with ViewModels; no external state management libraries for MVP.**

### Research

#### Option A: MVVM + ViewModels (SwiftUI standard)
- **Pros**: SwiftUI-native; @Published properties for reactive UI; simple to understand
- **Cons**: ViewModels become fat if not careful; harder to trace state mutations in complex apps
- **Example**: `@Published var jobs: [Job] = []`

#### Option B: Redux (Redux-Swift)
- **Pros**: Centralized state; predictable mutations; good for debugging state history
- **Cons**: Boilerplate; overkill for MVP; requires learning curve
- **Not Recommended**: MVP has linear user flows; Redux better for complex multi-user interactions

#### Option C: MVI (Model-View-Intent)
- **Pros**: Functional paradigm; unidirectional data flow
- **Cons**: Not idiomatic Swift; requires RxSwift or Combine
- **Not Recommended**: MVVM is Apple-recommended pattern for SwiftUI

### Chosen Implementation
**MVVM with ViewModels.**

```swift
@MainActor
class JobsListViewModel: ObservableObject {
    @Published var jobs: [Job] = []
    @Published var isLoading = false
    @Published var error: APIError?

    private let jobService: JobService

    func fetchJobs() async {
        isLoading = true
        do {
            jobs = try await jobService.fetchAll()
            error = nil
        } catch let err as APIError {
            error = err
        }
        isLoading = false
    }
}
```

### Rationale
- **Principle V (Simplicity)**: MVVM is SwiftUI standard; no learning curve
- **Scalability**: If state grows complex, can refactor to Redux later (backwards compatible)
- **MVP Scope**: 3-4 ViewModels is manageable without centralized state

---

## 4. UI Framework: SwiftUI vs. UIKit

### Decision
**SwiftUI for MVP; UIKit interop if needed for advanced features (P3+).**

### Research

#### Option A: SwiftUI (iOS 13+)
- **Pros**: Declarative; reactive (bindings); modern; code-first UI
- **Cons**: Some APIs not available until iOS 15+; animation complexity; smaller library of third-party components
- **Requirement**: iOS 15.0+ per constitution (no limitation)

#### Option B: UIKit (iOS 2+)
- **Pros**: Mature; extensive documentation; every UI pattern possible
- **Cons**: Imperative; verbose; manual view lifecycle management
- **Not Recommended**: SwiftUI is the direction Apple is moving

#### Option C: Hybrid (SwiftUI + UIKit)
- **Pros**: Best of both; SwiftUI for new views, UIKit for complex ones
- **Cons**: More complex; requires understanding both frameworks
- **Use Later if Needed**: For custom share sheet or advanced transcript rendering

### Chosen Implementation
**SwiftUI for all MVP views; UIKit interop only if needed.**

```swift
struct JobsListView: View {
    @StateObject var viewModel = JobsListViewModel()

    var body: some View {
        NavigationStack {
            if viewModel.jobs.isEmpty {
                Text("No jobs yet. Share a YouTube URL to get started.")
            } else {
                List(viewModel.jobs) { job in
                    NavigationLink(destination: JobDetailView(job: job)) {
                        JobRowView(job: job)
                    }
                }
            }
            .toolbar { /* ... */ }
        }
    }
}
```

### Rationale
- **Principle V (Simplicity)**: SwiftUI is modern Apple standard; less code than UIKit
- **Alignment with Constitution**: No constraints against SwiftUI; iOS 15.0+ requirement allows all needed APIs
- **Future-Proof**: Apple's investment in SwiftUI; UIKit relegated to legacy/specialized use

---

## 5. Concurrency Model: async/await vs. Combine vs. Callbacks

### Decision
**async/await for all asynchronous operations; Combine only if reactive streams needed (P3+).**

### Research

#### Option A: async/await (Swift 5.5+)
- **Pros**: Readable (structured concurrency); integrates with Swift standard library; iOS 13+
- **Cons**: Requires understanding of Task, MainActor; still evolving with Swift language
- **Example**: `let data = try await fetchData()`

#### Option B: Combine (Apple's reactive framework)
- **Pros**: Powerful for complex asynchronous flows; integrates with SwiftUI
- **Cons**: Steep learning curve; boilerplate; not needed for linear request/response
- **Use If**: Complex polling, chained requests, or multicasting

#### Option C: Callbacks/Closures (legacy)
- **Pros**: Works on older iOS versions
- **Cons**: Pyramid of doom; error handling complex; legacy
- **Not Recommended**: Obsolete with async/await

### Chosen Implementation
**async/await for all network calls and data fetching.**

```swift
@MainActor
func fetchJobs() async {
    do {
        let jobs = try await jobService.fetchAll()
        self.jobs = jobs
    } catch {
        self.error = error as? APIError
    }
}

// Called from SwiftUI
.task {
    await viewModel.fetchJobs()
}
```

### Rationale
- **Principle V (Simplicity)**: async/await is the Swift standard; cleaner than Combine for simple flows
- **Readability**: Code reads almost like synchronous; easy for team to understand
- **Future-Proof**: async/await is the direction Swift concurrency is moving

---

## 6. Offline Handling: NWPathMonitor vs. Reachability

### Decision
**NWPathMonitor (Apple's Network framework) for offline detection.**

### Research

#### Option A: NWPathMonitor (iOS 12+)
- **Pros**: Official Apple framework; low overhead; detects network type (WiFi, cellular)
- **Cons**: Slightly newer API; requires importing Network framework
- **Example**: `NWPathMonitor().pathUpdateHandler = { path in ... }`

#### Option B: Reachability (third-party, legacy)
- **Pros**: Well-known; widely used
- **Cons**: Legacy; deprecated by Apple; unnecessary external dependency
- **Not Recommended**: Apple replaced with NWPathMonitor

#### Option C: URLSession response codes only
- **Pros**: Simplest; no extra framework
- **Cons**: Detects failures only after request fails; doesn't proactively detect offline
- **Use If**: Offline detection not critical

### Chosen Implementation
**NWPathMonitor.**

```swift
class NetworkMonitor: ObservableObject {
    @Published var isOnline = true

    private let monitor = NWPathMonitor()

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isOnline = path.status == .satisfied
            }
        }
        monitor.start(queue: DispatchQueue.global())
    }
}
```

### Rationale
- **Principle V (Simplicity)**: Official Apple framework; zero external dependencies
- **Proactive Detection**: Detects offline before API calls; enables offline UI early
- **Resource Efficiency**: NWPathMonitor is optimized by iOS team

---

## 7. Retry Strategy: Manual vs. Auto-Retry with Exponential Backoff

### Decision
**Manual retry only for MVP (clarified in specification Q3); auto-retry can be added in P3.**

### Research

#### Option A: Manual Retry (user taps Retry button)
- **Pros**: User has control; simple to implement; predictable behavior
- **Cons**: Requires user action; less convenient for transient failures
- **User Flow**: Job shows "Failed" → User taps "Retry" → Job back to "Pending" → API retries

#### Option B: Auto-Retry with Exponential Backoff
- **Pros**: Automatic recovery from transient failures; better UX for network blips
- **Cons**: More code; potential for request storms; users unaware of retries
- **Implementation**: 3 retries at 1s, 2s, 4s intervals before showing error
- **Future Enhancement**: Can add this in P3 after observing production behavior

#### Option C: Smart Retry (auto-retry transient, manual for permanent)
- **Pros**: Best of both; users don't retry impossible jobs
- **Cons**: Complex; requires classifying errors (transient vs. permanent)
- **Use In**: P3+ when we have better error categorization from API

### Chosen Implementation
**Manual Retry for MVP.**

From specification clarification Q3: "Manual retry only for MVP; user taps 'Retry' button on failed job. No automatic retries. Simple, predictable, aligns with YAGNI principle."

```swift
// User taps "Retry" button in JobsListView
func retryJob(_ job: Job) async {
    // Option 1: Call job-specific retry endpoint
    // await jobService.retry(jobId: job.id)

    // Option 2: Change state to Pending locally; next polling cycle picks it up
    if var failedJob = jobs.first(where: { $0.id == job.id }) {
        failedJob.status = .pending
        failedJob.errorMessage = nil
        // Persist state change (local state or API call)
    }
}
```

### Rationale
- **Constitution Principle V (YAGNI)**: Don't add auto-retry complexity until needed
- **User Control**: Users understand what's happening; manual retry is explicit
- **Simplicity**: Less code; fewer edge cases in MVP
- **Future Enhancement**: Easy to add auto-retry in P3 if metrics show high retry rate for transient errors

---

## 8. Data Persistence: In-Memory vs. Core Data vs. Persistent API Calls

### Decision
**In-memory for MVP; no local database. All data fetched from API on app launch and during polling.**

### Research

#### Option A: In-Memory Only (current decision)
- **Pros**: Zero complexity; no database setup; no sync conflicts
- **Cons**: Data lost on app restart; no offline viewing of past transcripts
- **Good For**: MVP with users who stay online; simple architecture

#### Option B: Core Data
- **Pros**: Local persistence; offline viewing of cached jobs/transcripts
- **Cons**: Complexity; sync with API required; potential conflicts
- **Good For**: Robust offline-first app; substantial user base
- **Future**: Can add if offline analytics show users need cached data

#### Option C: Realm Database
- **Pros**: Simpler API than Core Data; mobile-optimized
- **Cons**: External dependency; still has sync complexity
- **Not Recommended**: Core Data if persistence needed; don't want external library

### Chosen Implementation
**In-Memory with API polling.**

```swift
@MainActor
class JobsListViewModel: ObservableObject {
    @Published var jobs: [Job] = []  // In-memory only

    func fetchJobs() async {
        jobs = try await jobService.fetchAll()  // Always fresh from API
    }

    // Polling every 5s (configurable)
    func startPolling() {
        Timer.scheduledTimer(withTimeInterval: pollingInterval, repeats: true) { _ in
            Task { await fetchJobs() }
        }
    }
}
```

### Rationale
- **Constitution Principle V (Simplicity)**: No database; no sync logic needed
- **Clarity**: Users always see current state from API; no confusion about stale local data
- **MVP Scope**: Users typically keep app in foreground while monitoring jobs
- **Future**: If offline viewing needed, add Core Data in P3+ with sync strategy

---

## 9. Testing Strategy: Unit vs. Integration vs. E2E

### Decision
**Unit tests only for MVP; integration tests for API contracts; no UI/E2E tests (per constitution Principle III).**

### Research

#### Option A: Unit Tests Only (chosen)
- **Pros**: Fast; isolated; no external dependencies needed
- **Cons**: Requires mocking (APIClient, NetworkMonitor); doesn't test full flow
- **Coverage**: APIClient, Services, ViewModels (~80% target)
- **Example**: Test that `JobsListViewModel.fetchJobs()` updates `jobs` array

#### Option B: Integration Tests
- **Pros**: Tests real API communication; catches serialization errors
- **Cons**: Slow; requires test server or mock API; flaky if network involved
- **Use For**: API contract validation (ensure mock matches real API)
- **Constitution Exception**: Per Principle III, allowed for features with external dependencies

#### Option C: UI/E2E Tests (not recommended)
- **Pros**: Tests entire user flow end-to-end
- **Cons**: Slow; brittle; hard to maintain; overkill for MVP
- **Not Recommended**: Per constitution, UI testing deferred to post-MVP
- **Constitution Note**: "No UI tests, no integration tests without explicit requirement"

#### Option D: Hybrid (Unit + Contract Tests)
- **Pros**: Fast unit tests; contract validation for API compatibility
- **Cons**: Slight duplication (mock API responses + real contracts)
- **Recommended**: Unit tests for logic; contract tests validate API responses match models

### Chosen Implementation
**Unit Tests + API Contract Validation.**

```swift
// Unit Test with Mock
@Test
func testFetchJobsSuccess() async {
    let mockClient = MockAPIClient()
    let viewModel = JobsListViewModel(jobService: JobService(client: mockClient))

    await viewModel.fetchJobs()

    #expect(viewModel.jobs.count == 2)
    #expect(viewModel.isLoading == false)
}

// Contract Validation Test
@Test
func testJobsAPIResponseDecoding() throws {
    let json = """
    [{"id": "1", "url": "...", "status": "Pending", "createdAt": "2025-12-09T10:00:00Z", "completedAt": null, "errorMessage": null}]
    """
    let jobs = try JSONDecoder().decode([Job].self, from: json.data(using: .utf8)!)
    #expect(jobs.count == 1)
}
```

### Rationale
- **Constitution Principle III**: Unit tests for business logic; contract tests for API integration (exception for external dependencies)
- **Speed**: Unit tests run in seconds; feedback-friendly for development
- **Coverage**: ~80% of business logic tested; UI layer (Views) excluded per constitution
- **Maintainability**: Mocks are easier to maintain than UI tests

---

## 10. Accessibility: Built-in SwiftUI vs. Afterthought

### Decision
**Accessibility-first from Phase 1; test with Dynamic Type and VoiceOver throughout development.**

### Research

#### Option A: Accessibility-First (chosen for Phase 1)
- **Pros**: Easier to build accessibly from start; lower rework cost; benefits all users
- **Cons**: Slight overhead in early development; test setup required
- **Practices**: Use `.font(.body)` not `.font(.system(size: 16))`; add `accessibilityLabel`; test with Dynamic Type

#### Option B: Accessibility as Polish (Phase 5)
- **Pros**: Faster initial development; focus on features first
- **Cons**: Rework cost; bugs harder to find late; doesn't scale
- **Not Recommended**: Harder to add accessible labels after UI built

#### Option C: Minimal Accessibility (not recommended)
- **Pros**: Fastest development
- **Cons**: Excludes users with disabilities; potential App Store rejection
- **Not Recommended**: Accessibility requirements for App Store

### Chosen Implementation
**Dynamic Type support from Phase 1; VoiceOver audit in Phase 5.**

```swift
// Accessible from the start
Text("No jobs yet")
    .font(.headline)  // Responds to Dynamic Type
    .accessibilityLabel("Empty state message")

Button("Retry") { /* */ }
    .accessibilityHint("Requeues this failed job for processing")
```

### Rationale
- **Inclusivity**: Accessibility benefits all users (older eyes, noisy environments, etc.)
- **App Store**: Accessibility required for approval; easier to pass if built-in
- **No Extra Cost**: SwiftUI has built-in accessibility support; just requires intent

---

## Summary of Key Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Share Sheet | App Intent + UIActivityViewController fallback | iOS 16+ modern, iOS 15 compatible |
| Networking | URLSession + async/await | Native, simple, testable |
| State Management | MVVM + ViewModels | SwiftUI standard, simple |
| UI Framework | SwiftUI | Modern, declarative, less code |
| Concurrency | async/await | Clean, structured, standard |
| Offline Detection | NWPathMonitor | Official Apple framework |
| Retry Strategy | Manual only (MVP) | YAGNI, user control, simplicity |
| Data Persistence | In-memory only | MVP simplicity, future extensible |
| Testing | Unit tests + contract validation | Constitution-aligned, fast feedback |
| Accessibility | Built-in from Phase 1 | Inclusive, low rework cost |

---

## Open Questions & Future Research

1. **Batching Requests**: Should `/api/v1/jobs` use pagination for large job lists? (P3 research)
2. **Rate Limiting**: Does API enforce rate limits? If so, what's strategy? (coordination with REST API team)
3. **Auth**: Will MVP always be no-auth, or should we design token-aware from start? (coordination with product)
4. **Transcript Caching**: Should transcripts be cached for offline viewing? (P3 decision based on user feedback)
5. **Share Extension**: Should we implement a Share Extension target (separate app extension)? Or just app-level share? (P3 enhancement)

---

## Conclusion

All technical decisions prioritize **Principle V (Simplicity)** from the constitution while maintaining **Principle II (Clean Architecture)** and **Principle I (Local-First)** constraints. The architecture is designed to evolve; P1 MVP is intentionally minimal, with clear paths to add complexity in P2+ if needed.
