# Quick Start Guide: iOS Client App Development

**Feature**: `004-ios-client-app`
**Date**: December 9, 2025
**For**: Developers starting work on the iOS app

---

## Overview

This guide gets you up and running to work on the iOS Client App feature in 30 minutes.

**What you'll have after this guide:**
- ✅ Local development environment configured
- ✅ iOS project building and running in Xcode simulator
- ✅ Mock API set up for offline testing
- ✅ Sample test case running
- ✅ Understanding of the project structure

---

## Prerequisites

### System Requirements
- **macOS**: 12.0 or later
- **Xcode**: 15.0 or later (includes Swift 6.0)
- **iOS Simulator**: iOS 15.0 or later (built into Xcode)
- **Optional**: Physical iPhone/iPad with iOS 15.0+ for testing

### Git & Repository
```bash
git clone https://github.com/mkerddev/lemmeread.git
cd lemmeread
git checkout 004-ios-client-app
```

---

## Step 1: Verify Development Environment (5 min)

### Check Xcode Version
```bash
xcode-select --print-path
# Should output: /Applications/Xcode.app/Contents/Developer

swift --version
# Should show Swift 5.9+ (6.0+ for this project)
```

### Verify Package Structure
```bash
# From repo root
ls -la Sources/Lemmeread-iOS/
# Should show: Lemmeread_iOSApp.swift, ContentView.swift, Assets.xcassets, etc.

ls -la Tests/Lemmeread-iOSTests/
# Should show test files for this feature
```

---

## Step 2: Open Xcode Project (2 min)

### Open Project
```bash
# Navigate to repo root
cd /path/to/lemmeread

# Open Xcode workspace
open Package.swift
```

Or in Xcode: **File → Open** → Select `Package.swift` from repo root

### Configure Scheme
1. In Xcode top menu: **Product → Scheme → Lemmeread-iOS** (should be auto-selected)
2. **Product → Destination → iPhone 15 simulator** (or your preferred simulator)

---

## Step 3: Build & Run (5 min)

### Build Project
```bash
# From Xcode: Product → Build (⌘B)
# Or from terminal:
cd /path/to/lemmeread
swift build -c debug
```

### Run in Simulator
```bash
# From Xcode: Product → Run (⌘R)
# Or from terminal:
swift run -c debug Lemmeread-iOS  # If available in Package.swift
```

You should see the iOS app launch in the simulator with a blank screen (MVP state before tasks are implemented).

### Verify Build Success
- ✅ No compiler errors
- ✅ App launches in simulator
- ✅ Simulator shows blank Lemmeread-iOS app window

---

## Step 4: Understand Project Structure (5 min)

### Source Files Hierarchy
```
Sources/Lemmeread-iOS/
├── Lemmeread_iOSApp.swift      # App entry point (main view)
├── ContentView.swift             # Root view (will become tab navigation)
├── Views/                        # SwiftUI views (Phase 2+)
├── Models/                       # Swift Codable models (Phase 1)
├── Services/                     # Business logic (APIClient, Services)
├── ViewModels/                   # MVVM state management (Phase 2+)
└── Utilities/                    # Constants, helpers, extensions
```

### Test Files Hierarchy
```
Tests/Lemmeread-iOSTests/
├── APIClientTests.swift          # Network layer tests
├── JobServiceTests.swift         # Job business logic tests
├── ViewModelTests/               # MVVM state management tests
├── Mocks/                        # MockAPIClient, test data
└── Fixtures/                     # JSON response examples
```

### What's Implemented vs. TODO
- ✅ **Phase 1 (Foundation)**: None yet (current state: template)
- 🔲 **Phase 2 (P1 Features)**: 23 tasks (US1-4: share, jobs, reader, API)
- 🔲 **Phase 3 (P2 Features)**: 10 tasks (US5-6: navigation, polling)
- 🔲 **Phase 4 (Offline)**: 6 tasks (offline detection, retry)
- 🔲 **Phase 5 (Polish)**: 13 tasks (accessibility, performance)

---

## Step 5: Run Tests (3 min)

### Run All Tests
```bash
# From Xcode: Product → Test (⌘U)
# Or from terminal:
swift test --filter Lemmeread_iOSTests
```

### Expected Output
```
Test Suite 'Lemmeread-iOSTests' started
Test Case '-[Lemmeread_iOSTests ...]' started
✓ All tests passed
```

---

## Step 6: Explore the Specification

### Read in This Order
1. **specs/004-ios-client-app/spec.md** (15 min) - User requirements
2. **specs/004-ios-client-app/plan.md** (10 min) - Implementation roadmap
3. **specs/004-ios-client-app/data-model.md** (5 min) - API models and contracts
4. **specs/004-ios-client-app/research.md** (optional) - Technical decisions
5. **specs/004-ios-client-app/tasks.md** (reference) - Detailed task breakdown

### Key Sections
- **Spec User Stories**: Understand what users want to do
- **Plan Phases**: See how tasks are organized
- **Data Model**: Understand Job, Transcript, Summary structures
- **API Contracts**: Know what endpoints app will call
- **Tasks**: Choose tasks to implement next

---

## Step 7: API Configuration for Development

### Configure API Base URL
Edit `Sources/Lemmeread-iOS/Utilities/Constants.swift`:

```swift
struct Constants {
    // Development: local macOS server
    static let apiBaseURL = "http://localhost:8080"

    // Staging: remote server
    // static let apiBaseURL = "https://staging-api.lemmeread.dev"

    // Production
    // static let apiBaseURL = "https://api.lemmeread.dev"

    static let summarizeEndpoint = "/api/v1/summarize"
    static let jobsEndpoint = "/api/v1/jobs"
    // ... more endpoints
}
```

### Test API Connectivity
```bash
# Verify REST API is running on your machine
curl -X GET http://localhost:8080/api/v1/jobs

# If running on different machine, update Constants.apiBaseURL
```

### Use Mock API for Offline Testing
If REST API not available locally, use MockAPIClient in tests:

```swift
let mockClient = MockAPIClient()
let jobService = JobService(apiClient: mockClient)
// Tests run without network
```

---

## Step 8: Debugging & Logging

### Enable Network Debugging
Add to `Lemmeread_iOSApp.swift` for development:

```swift
@main
struct Lemmeread_iOSApp: App {
    init() {
        #if DEBUG
        URLProtocol.registerClass(DebugURLProtocol.self)
        #endif
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

### View Network Requests
```bash
# In Xcode Debug Navigator:
# - Open Debug console (View → Debug Area → Show Console)
# - Filter by "URLSession" to see network activity
# - Breakpoint in APIClient to inspect request/response
```

### Logging Best Practices
```swift
import os.log

let logger = Logger(subsystem: "com.lemmeread.ios", category: "APIClient")

func fetchJobs() async {
    logger.info("Fetching jobs from /api/v1/jobs")
    do {
        let jobs = try await apiClient.get("/api/v1/jobs")
        logger.info("Fetched \(jobs.count) jobs")
    } catch {
        logger.error("Failed to fetch jobs: \(error)")
    }
}
```

---

## Step 9: Development Workflow

### Daily Workflow
1. **Start**: Pull latest `main` branch, merge into `004-ios-client-app`
2. **Work**: Pick a task from `specs/004-ios-client-app/tasks.md`
3. **Code**: Implement in appropriate file (Views, Services, ViewModels, etc.)
4. **Test**: Write unit tests; run tests locally (`⌘U`)
5. **Commit**: `git commit -m "[T###] Feature description"` (include task ID)
6. **Push**: `git push origin 004-ios-client-app`
7. **PR**: Create pull request; link to task ID in PR description

### Code Organization Tips
- **Never import from LemmereadCore**: Use REST API instead (Principle II)
- **Always mock APIClient in tests**: No real network calls in tests
- **Use @StateObject in Views**: For ViewModels to persist across redraws
- **Keep Views under 200 lines**: Break into smaller components if needed
- **Document API assumptions**: Comments about expected JSON response format

### Common Tasks
```bash
# Run tests with coverage
swift test --configuration debug

# Format code
swift-format -i -r Sources/ Tests/

# Check for warnings
swift build -Xswiftc -Wall

# Build for device
xcodebuild -scheme Lemmeread-iOS -destination generic/platform=iOS
```

---

## Step 10: Known Limitations & Gotchas

### Share Sheet Testing
- **Limitation**: Share sheet cannot be fully tested in simulator
- **Workaround**: Test on physical device; or use mock URL input for development
- **Note**: UIActivityViewController works in simulator; App Intent does not

### Network Timeouts
- **Default**: 60 seconds for API requests
- **Issue**: Long-running transcription jobs may timeout
- **Solution**: Increase timeout in APIClient if needed; or use streaming responses (P3)

### Simulator Performance
- **Limitation**: Simulator slower than device, especially for large job lists
- **Workaround**: Test with 10-20 jobs in simulator; validate with 50+ on device (success criterion SC-002)

### SwiftUI Previews
- **Limitation**: Previews don't support async/await or networking
- **Workaround**: Use mock data; create PreviewContainer with MockAPIClient

---

## Step 11: Common Commands Reference

```bash
# Build and run
swift build -c debug  # Debug build (fast compilation, slow execution)
swift build -c release  # Release build (slow compilation, fast execution)

# Run tests
swift test  # All tests
swift test --filter "JobServiceTests"  # Specific test
swift test --verbose  # Show test output

# Clean & rebuild
swift package clean
swift build -c debug

# Check dependencies
swift package describe

# Update dependencies
swift package update

# Format code (install with: brew install swift-format)
swift-format -i -r Sources/

# Lint
swiftlint lint Sources/  # Install with: brew install swiftlint
```

---

## Step 12: Getting Help

### Documentation References
- **Spec**: `specs/004-ios-client-app/spec.md` - Feature requirements
- **Plan**: `specs/004-ios-client-app/plan.md` - Architecture and phases
- **Data Model**: `specs/004-ios-client-app/data-model.md` - API contracts
- **Research**: `specs/004-ios-client-app/research.md` - Technical decisions
- **Tasks**: `specs/004-ios-client-app/tasks.md` - Detailed task breakdown

### Apple Documentation
- **SwiftUI**: https://developer.apple.com/xcode/swiftui/
- **URLSession**: https://developer.apple.com/documentation/foundation/urlsession
- **Swift Testing**: https://developer.apple.com/documentation/testing
- **App Intent**: https://developer.apple.com/documentation/AppIntents

### Debugging Resources
- **Xcode Help**: Menu → Help → Xcode Help → Search "debug"
- **Apple Videos**: WWDC sessions (search for SwiftUI, async/await, URLSession)

---

## Checklist: Ready to Start Development?

- [ ] Xcode 15+ installed and working
- [ ] Swift 6.0+ verified
- [ ] iOS app project opens and builds
- [ ] Tests run successfully
- [ ] Specification documents read
- [ ] API base URL configured in Constants.swift
- [ ] Understand project structure (Sources/, Tests/ hierarchy)
- [ ] Know which phase you're implementing (Phase 1-5)
- [ ] Familiar with MVVM pattern (ViewModels, @Published, @StateObject)
- [ ] Ready to pick first task from tasks.md and start coding

---

## Next Steps

1. **Pick a task** from `specs/004-ios-client-app/tasks.md` starting with Phase 1 (T001-T019)
2. **Read task requirements** and acceptance criteria
3. **Create a branch** for your task: `git checkout -b t001-project-structure`
4. **Implement the task** following the project structure
5. **Write tests** for business logic (Services, ViewModels)
6. **Test locally** with `swift test` and `⌘R` in simulator
7. **Commit and push** to feature branch `004-ios-client-app`
8. **Open pull request** for review

**Happy coding!** 🚀
