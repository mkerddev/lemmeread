# API Contract: GET /api/v1/jobs

## Endpoint
`GET /api/v1/jobs`

## Description
Retrieve all queued and in-progress video summarization tasks with their current status, timestamps, and metadata.

## Request

### Headers
None required

### Query Parameters
None

## Response

### Success (200 OK)
Returns an array of all tasks in the system.

```json
[
  {
    "task_id": "550e8400-e29b-41d4-a716-446655440000",
    "video_id": "dQw4w9WgXcQ",
    "video_url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    "status": "downloading",
    "error_reason": null,
    "created_at": "2025-12-08T23:30:00Z",
    "updated_at": "2025-12-08T23:30:15Z"
  },
  {
    "task_id": "660f9511-f3ac-52e5-b827-557766551111",
    "video_id": "anotherVideoID",
    "video_url": "https://youtu.be/anotherVideoID",
    "status": "completed",
    "error_reason": null,
    "created_at": "2025-12-08T23:25:00Z",
    "updated_at": "2025-12-08T23:26:30Z"
  }
]
```

### Empty Response (200 OK)
When no tasks exist:

```json
[]
```

### Response Fields
| Field | Type | Description |
|-------|------|-------------|
| `task_id` | string (UUID) | Unique identifier for the task |
| `video_id` | string | Extracted YouTube video ID |
| `video_url` | string | Original video URL from request |
| `status` | string | Task status: `pending`, `downloading`, `summarizing`, `completed`, `failed` |
| `error_reason` | string \| null | Error description if status is `failed` |
| `created_at` | string (ISO8601) | Task creation timestamp |
| `updated_at` | string (ISO8601) | Last status update timestamp |

### Task Statuses
- `pending`: Task queued, not yet started
- `downloading`: Transcript download in progress
- `summarizing`: Summarization in progress
- `completed`: Successfully completed
- `failed`: Failed with error (see `error_reason`)

## Behavior

### Ordering
Tasks are returned in database order (typically creation order).

### Performance Target
- Response time: <2 seconds for up to 1000 tasks
- Pagination: Not implemented in MVP (all tasks returned)

### Use Case
Clients can poll this endpoint to monitor the status of submitted jobs and update UI accordingly.

## Example Usage

### cURL
```bash
curl http://localhost:8080/api/v1/jobs
```

### Swift (URLSession)
```swift
let url = URL(string: "http://localhost:8080/api/v1/jobs")!
let task = URLSession.shared.dataTask(with: url) { data, response, error in
    guard let data = data else { return }
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let tasks = try? decoder.decode([QueuedTask].self, from: data)
}
task.resume()
```
