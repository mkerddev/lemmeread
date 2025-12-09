# Data Model: iOS Client App

**Feature**: `004-ios-client-app`
**Date**: December 9, 2025

## Swift Model Definitions

All models are codable (Codable protocol) to enable automatic JSON serialization/deserialization from REST API responses.

### Job

```swift
struct Job: Identifiable, Codable {
    let id: String                    // Unique identifier (UUID or server-assigned)
    let url: String                   // YouTube video URL
    let status: JobStatus             // Pending, Processing, Completed, Failed
    let createdAt: Date               // ISO 8601 timestamp
    let completedAt: Date?            // Null until job completes
    let errorMessage: String?         // Null if no error; contains error reason if failed

    enum JobStatus: String, Codable {
        case pending = "Pending"
        case processing = "Processing"
        case completed = "Completed"
        case failed = "Failed"
    }

    // Computed properties for UI
    var isCompleted: Bool { status == .completed }
    var isFailed: Bool { status == .failed }
    var isProcessing: Bool { status == .processing }
    var isPending: Bool { status == .pending }
}
```

**Job State Machine** (from clarifications):
```
Pending ──→ Processing ──→ Completed ✓
  ↑                            │
  └────────────────────────────┘ (via Retry on failure)

Pending ──→ Processing ──→ Failed ✗
  ↑                           │
  └───────────────────────────┘ (via Retry)
```

**API Contract**: `POST /api/v1/summarize` (request: `{url: String}`) → returns `Job` object
**API Contract**: `GET /api/v1/jobs` → returns `[Job]` array
**API Contract**: `GET /api/v1/jobs/{id}` → returns single `Job`
**API Contract**: `DELETE /api/v1/jobs/{id}` → returns 200 OK

---

### Transcript

```swift
struct Transcript: Codable {
    let jobId: String           // Reference to Job.id
    let text: String            // Original video transcript
    let wordCount: Int          // Number of words in transcript
}
```

**API Contract**: `GET /api/v1/transcripts/{jobId}` → returns `Transcript` object

---

### Summary

```swift
struct Summary: Codable {
    let jobId: String           // Reference to Job.id
    let text: String            // AI-generated summary
    let generatedAt: Date       // ISO 8601 timestamp when summary was created
}
```

**Note**: Summary is returned as part of Job detail response (see Job contract) or as separate endpoint if needed.

---

### APIError

```swift
enum APIError: Error, LocalizedError {
    case networkFailure(String)        // "Check your connection" (network timeout, no internet)
    case serverError(Int, String)      // "Server error, try again later" (5xx responses)
    case invalidURL                    // "URL is not a valid YouTube link"
    case jsonParseError(String)        // Decoding failure
    case unknown(String)               // Generic error

    var errorDescription: String? {
        switch self {
        case .networkFailure(let msg):
            return "Network Error: \(msg). Check your connection."
        case .serverError(let code, let msg):
            return "Server Error (\(code)): \(msg). Try again later."
        case .invalidURL:
            return "URL is not a valid YouTube link. Please share a valid YouTube video."
        case .jsonParseError(let msg):
            return "Failed to parse response: \(msg)"
        case .unknown(let msg):
            return "Unknown error: \(msg)"
        }
    }
}
```

---

## REST API Response Contracts

### POST /api/v1/summarize

**Request**:
```json
{
    "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ"
}
```

**Success Response (200 OK)**:
```json
{
    "id": "job-uuid-12345",
    "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    "status": "Pending",
    "createdAt": "2025-12-09T14:30:00Z",
    "completedAt": null,
    "errorMessage": null
}
```

**Error Response (400 Bad Request)**:
```json
{
    "error": "invalid_url",
    "message": "URL is not a valid YouTube link"
}
```

**Error Response (5xx Server Error)**:
```json
{
    "error": "server_error",
    "message": "Internal server error"
}
```

---

### GET /api/v1/jobs

**Response (200 OK)**:
```json
[
    {
        "id": "job-uuid-1",
        "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        "status": "Completed",
        "createdAt": "2025-12-09T10:00:00Z",
        "completedAt": "2025-12-09T10:05:00Z",
        "errorMessage": null
    },
    {
        "id": "job-uuid-2",
        "url": "https://www.youtube.com/watch?v=jNQXAC9IVRw",
        "status": "Processing",
        "createdAt": "2025-12-09T14:00:00Z",
        "completedAt": null,
        "errorMessage": null
    },
    {
        "id": "job-uuid-3",
        "url": "https://www.youtube.com/watch?v=invalid",
        "status": "Failed",
        "createdAt": "2025-12-09T14:30:00Z",
        "completedAt": "2025-12-09T14:31:00Z",
        "errorMessage": "Transcript not available for this video"
    }
]
```

---

### GET /api/v1/jobs/{id}

**Response (200 OK)**:
```json
{
    "id": "job-uuid-12345",
    "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    "status": "Completed",
    "createdAt": "2025-12-09T10:00:00Z",
    "completedAt": "2025-12-09T10:05:00Z",
    "errorMessage": null
}
```

---

### GET /api/v1/transcripts/{id}

**Response (200 OK)**:
```json
{
    "jobId": "job-uuid-12345",
    "text": "Hello, this is the transcript of the video. It contains all the spoken words...",
    "wordCount": 1250
}
```

**Note**: Summary is either returned here or in a separate response depending on REST API implementation.

---

### DELETE /api/v1/jobs/{id}

**Response (200 OK)**:
```json
{
    "success": true,
    "message": "Job deleted"
}
```

**Error Response (404 Not Found)**:
```json
{
    "error": "not_found",
    "message": "Job not found"
}
```

---

## Data Flow Diagrams

### Share Sheet to Jobs List
```
User shares YouTube URL in Safari
         ↓
ShareSheetHandler.extractURL()
         ↓
UIActivityViewController or App Intent receives URL
         ↓
APIClient.post("/api/v1/summarize", body: {url})
         ↓
Receive Job (status: "Pending")
         ↓
Store in JobsListViewModel.jobs array
         ↓
JobsListView updates and displays new job
```

### Fetch Jobs List
```
JobsListView.onAppear()
         ↓
JobsListViewModel.fetchJobs()
         ↓
APIClient.get("/api/v1/jobs")
         ↓
Decode response to [Job]
         ↓
Store in viewModel.jobs
         ↓
View refreshes and displays all jobs
```

### View Transcript & Summary
```
User taps job in JobsListView
         ↓
JobDetailView.onAppear()
         ↓
JobDetailViewModel.fetchTranscript(jobId)
         ↓
APIClient.get("/api/v1/transcripts/{id}")
         ↓
Decode Transcript
         ↓
TranscriptReaderView receives Transcript and Summary
         ↓
Display with tabs/segmented control
```

---

## Error Handling Scenarios

| Scenario | HTTP Status | Error Model | User Message |
|----------|------------|------------|--------------|
| No internet connection | Timeout | `APIError.networkFailure` | "Check your connection" |
| Invalid YouTube URL | 400 | `APIError.invalidURL` | "URL is not a valid YouTube link" |
| API server down | 500+ | `APIError.serverError` | "Server error, try again later" |
| Transcript not available | 404 | `APIError.unknown` | "Transcript not available for this video" |
| JSON decode failure | 200 (bad JSON) | `APIError.jsonParseError` | "Failed to parse response" |

---

## Caching Strategy

- **URL Cache**: URLSession automatically caches HTTP responses using URLCache; max 10MB
- **Job List**: Refreshed on app foreground, every polling interval (default 5s), and after mutations (delete, retry)
- **Transcript**: Cached in memory for current job; cleared when navigating away
- **No Persistent Cache**: No Core Data; all data re-fetched from API on app launch

---

## Testing Data Models

### Mock Job for Testing

```swift
extension Job {
    static func mock(
        id: String = "test-job-1",
        url: String = "https://www.youtube.com/watch?v=test",
        status: Job.JobStatus = .pending,
        createdAt: Date = Date(),
        completedAt: Date? = nil,
        errorMessage: String? = nil
    ) -> Job {
        Job(id: id, url: url, status: status, createdAt: createdAt,
            completedAt: completedAt, errorMessage: errorMessage)
    }
}
```

### Mock API Responses (JSON files in Tests/Fixtures/)

- `job-pending.json`: Job with Pending status
- `job-completed.json`: Job with Completed status
- `job-failed.json`: Job with Failed status
- `jobs-list.json`: Array of 10 mock jobs
- `transcript.json`: Mock transcript
- `error-invalid-url.json`: Error response for invalid URL
- `error-server.json`: Server error response
