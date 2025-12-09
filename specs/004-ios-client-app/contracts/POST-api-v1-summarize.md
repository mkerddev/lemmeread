# POST /api/v1/summarize

**Purpose**: Submit a YouTube URL for transcript download and summarization

## Request

**Method**: `POST`
**Endpoint**: `/api/v1/summarize`
**Content-Type**: `application/json`

### Request Body

```json
{
    "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ"
}
```

**Fields**:
- `url` (string, required): Valid YouTube video URL

## Response

### Success Response (200 OK)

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

**Fields**:
- `id` (string): Unique job identifier
- `url` (string): Original YouTube URL
- `status` (string): Job status - one of: `Pending`, `Processing`, `Completed`, `Failed`
- `createdAt` (string): ISO 8601 timestamp of job creation
- `completedAt` (string|null): ISO 8601 timestamp of completion, null if not completed
- `errorMessage` (string|null): Error message if job failed, null otherwise

### Error Responses

#### 400 Bad Request - Invalid URL

```json
{
    "error": "invalid_url",
    "message": "URL is not a valid YouTube link"
}
```

#### 500 Internal Server Error

```json
{
    "error": "server_error",
    "message": "Internal server error"
}
```

## Examples

### cURL Example

```bash
curl -X POST http://localhost:8080/api/v1/summarize \
  -H "Content-Type: application/json" \
  -d '{"url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ"}'
```

### Swift Example

```swift
let apiClient = URLSessionAPIClient()
struct SummarizeRequest: Encodable {
    let url: String
}

let request = SummarizeRequest(url: "https://www.youtube.com/watch?v=dQw4w9WgXcQ")
let job: Job = try await apiClient.post("/api/v1/summarize", body: request)
print("Job created with ID: \(job.id)")
```

## Notes

- YouTube URL validation happens on the server
- Job is created in `Pending` status immediately
- Client should poll job status to track progress
- Invalid URLs return 400 error with descriptive message
