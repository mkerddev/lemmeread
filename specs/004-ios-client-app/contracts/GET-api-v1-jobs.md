# GET /api/v1/jobs

**Purpose**: Retrieve list of all jobs

## Request

**Method**: `GET`
**Endpoint**: `/api/v1/jobs`
**Content-Type**: N/A (no request body)

## Response

### Success Response (200 OK)

```json
[
    {
        "id": "job-uuid-12345",
        "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        "status": "Completed",
        "createdAt": "2025-12-09T14:30:00Z",
        "completedAt": "2025-12-09T14:32:15Z",
        "errorMessage": null
    },
    {
        "id": "job-uuid-67890",
        "url": "https://www.youtube.com/watch?v=abc123",
        "status": "Processing",
        "createdAt": "2025-12-09T14:35:00Z",
        "completedAt": null,
        "errorMessage": null
    },
    {
        "id": "job-uuid-54321",
        "url": "https://www.youtube.com/watch?v=xyz789",
        "status": "Failed",
        "createdAt": "2025-12-09T14:20:00Z",
        "completedAt": null,
        "errorMessage": "Video not found"
    }
]
```

**Response**: Array of Job objects

**Job Fields**:
- `id` (string): Unique job identifier
- `url` (string): Original YouTube URL
- `status` (string): One of: `Pending`, `Processing`, `Completed`, `Failed`
- `createdAt` (string): ISO 8601 timestamp
- `completedAt` (string|null): ISO 8601 timestamp, null if not completed
- `errorMessage` (string|null): Error details if failed

### Error Responses

#### 500 Internal Server Error

```json
{
    "error": "server_error",
    "message": "Failed to retrieve jobs"
}
```

## Examples

### cURL Example

```bash
curl -X GET http://localhost:8080/api/v1/jobs
```

### Swift Example

```swift
let apiClient = URLSessionAPIClient()
let jobs: [Job] = try await apiClient.get("/api/v1/jobs")
print("Retrieved \(jobs.count) jobs")
```

## Notes

- Returns empty array `[]` if no jobs exist
- Jobs are ordered by creation date (newest first) by default
- No pagination in MVP; all jobs returned
- Client should implement local filtering/sorting for better UX
