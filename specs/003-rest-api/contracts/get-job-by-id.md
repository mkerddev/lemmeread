# GET /api/v1/jobs/:id - Retrieve Single Job by Task ID

## Endpoint
```
GET /api/v1/jobs/:id
```

## Description
Retrieves a single queued job (task) by its unique task ID. Returns detailed information about the job's status, video information, and timestamps.

## Path Parameters
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `id` | String | Yes | The unique task ID (UUID format) |

## Request Headers
```
Accept: application/json
```

## Response

### Success Response (200 OK)
Returns the job details wrapped in a standard API response.

**Response Body:**
```json
{
  "success": true,
  "data": {
    "task_id": "550e8400-e29b-41d4-a716-446655440000",
    "video_id": "dQw4w9WgXcQ",
    "video_url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    "status": "completed",
    "error_reason": null,
    "created_at": "2025-12-09T10:30:00Z",
    "updated_at": "2025-12-09T10:32:15Z"
  },
  "error": null
}
```

**Status Values:**
- `pending`: Task created, waiting to be processed
- `downloading`: Currently downloading YouTube transcript
- `summarizing`: Currently generating AI summary
- `completed`: Successfully processed
- `failed`: Processing failed (see `error_reason` for details)

### Error Responses

**400 Bad Request** - Invalid request (missing task ID)
```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "INVALID_REQUEST",
    "message": "Missing task ID in request path"
  }
}
```

**404 Not Found** - Task does not exist
```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "NOT_FOUND",
    "message": "Task not found"
  }
}
```

## Example Usage

### cURL
```bash
curl -X GET http://localhost:8080/api/v1/jobs/550e8400-e29b-41d4-a716-446655440000 \
  -H "Accept: application/json"
```

### JavaScript (fetch)
```javascript
const taskId = "550e8400-e29b-41d4-a716-446655440000";
const response = await fetch(`http://localhost:8080/api/v1/jobs/${taskId}`);
const result = await response.json();

if (result.success) {
  console.log(`Task status: ${result.data.status}`);
} else {
  console.error(`Error: ${result.error.message}`);
}
```

### Swift (URLSession)
```swift
let taskId = "550e8400-e29b-41d4-a716-446655440000"
let url = URL(string: "http://localhost:8080/api/v1/jobs/\(taskId)")!

let (data, response) = try await URLSession.shared.data(from: url)
let result = try JSONDecoder().decode(APIResponse<QueuedTask>.self, from: data)

if result.success, let task = result.data {
    print("Task status: \(task.status)")
}
```

## Notes
- Task IDs are UUIDs generated when creating a new summarization job
- To get all jobs, use `GET /api/v1/jobs` instead
- Completed tasks can be queried for their transcripts via `GET /api/v1/transcripts`
- Tasks remain in the database until explicitly deleted
