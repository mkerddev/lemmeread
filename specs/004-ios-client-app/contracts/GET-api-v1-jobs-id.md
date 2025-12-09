# GET /api/v1/jobs/{id}

**Purpose**: Retrieve details of a specific job by ID

## Request

**Method**: `GET`
**Endpoint**: `/api/v1/jobs/{id}`
**Content-Type**: N/A (no request body)

**URL Parameters**:
- `id` (string, required): Job identifier

## Response

### Success Response (200 OK)

```json
{
    "id": "job-uuid-12345",
    "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    "status": "Completed",
    "createdAt": "2025-12-09T14:30:00Z",
    "completedAt": "2025-12-09T14:32:15Z",
    "errorMessage": null
}
```

**Fields**:
- `id` (string): Unique job identifier
- `url` (string): Original YouTube URL
- `status` (string): One of: `Pending`, `Processing`, `Completed`, `Failed`
- `createdAt` (string): ISO 8601 timestamp of job creation
- `completedAt` (string|null): ISO 8601 timestamp of completion
- `errorMessage` (string|null): Error message if job failed

### Error Responses

#### 404 Not Found

```json
{
    "error": "not_found",
    "message": "Job not found"
}
```

#### 500 Internal Server Error

```json
{
    "error": "server_error",
    "message": "Failed to retrieve job"
}
```

## Examples

### cURL Example

```bash
curl -X GET http://localhost:8080/api/v1/jobs/job-uuid-12345
```

### Swift Example

```swift
let apiClient = URLSessionAPIClient()
let job: Job = try await apiClient.get("/api/v1/jobs/job-uuid-12345")
print("Job status: \(job.status)")
```

## Notes

- Used for polling job status updates
- Client should poll at 3-10 second intervals (configurable)
- Stop polling when status is `Completed` or `Failed`
- Returns 404 if job ID doesn't exist
