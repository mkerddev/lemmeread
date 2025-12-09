# GET /api/v1/transcripts/{jobId}/summary

**Purpose**: Retrieve AI-generated summary for a completed job

## Request

**Method**: `GET`
**Endpoint**: `/api/v1/transcripts/{jobId}/summary`
**Content-Type**: N/A (no request body)

**URL Parameters**:
- `jobId` (string, required): Job identifier

## Response

### Success Response (200 OK)

```json
{
    "jobId": "job-uuid-12345",
    "text": "This video discusses the key principles of software architecture. Main points include:\n\n• Separation of concerns for maintainability\n• Protocol-based abstraction for testability\n• Single responsibility principle\n\nThe presenter emphasizes practical application of these concepts in real-world projects.",
    "generatedAt": "2025-12-09T14:32:10Z"
}
```

**Fields**:
- `jobId` (string): Job identifier (matches request parameter)
- `text` (string): AI-generated summary text
- `generatedAt` (string): ISO 8601 timestamp of summary generation

### Error Responses

#### 404 Not Found

```json
{
    "error": "not_found",
    "message": "Summary not found for job"
}
```

**Reasons**:
- Job doesn't exist
- Job hasn't completed yet
- Job failed during processing

#### 500 Internal Server Error

```json
{
    "error": "server_error",
    "message": "Failed to retrieve summary"
}
```

## Examples

### cURL Example

```bash
curl -X GET http://localhost:8080/api/v1/transcripts/job-uuid-12345/summary
```

### Swift Example

```swift
let apiClient = URLSessionAPIClient()
let summary: Summary = try await apiClient.get("/api/v1/transcripts/job-uuid-12345/summary")
print("Summary: \(summary.text)")
```

## Notes

- Only available for jobs with `Completed` status
- Summary generated using local LLM (FoundationModels on macOS)
- Typically 10-20% of original transcript length
- Formatted with bullet points for readability
- `generatedAt` timestamp useful for cache invalidation
- Client can fetch transcript and summary in parallel for better performance
