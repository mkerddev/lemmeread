# API Contract: POST /api/v1/summarize

## Endpoint
`POST /api/v1/summarize`

## Description
Submit a YouTube video URL for transcript download and summarization. The API extracts the video ID, creates a background job, and returns a task object with status tracking information.

## Request

### Headers
- `Content-Type: application/json` (required)

### Body
```json
{
  "video_url": "https://www.youtube.com/watch?v=VIDEO_ID"
}
```

### Parameters
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `video_url` | string | Yes | YouTube video URL in any supported format |

### Supported URL Formats
1. `https://www.youtube.com/watch?v=VIDEO_ID`
2. `https://youtube.com/watch?v=VIDEO_ID`
3. `https://youtu.be/VIDEO_ID`
4. `https://www.youtube.com/embed/VIDEO_ID`
5. `https://www.youtube.com/v/VIDEO_ID`
6. `https://m.youtube.com/watch?v=VIDEO_ID`
7. `https://www.youtube.com/watch?v=VIDEO_ID&feature=share`
8. `https://youtu.be/VIDEO_ID?si=SHARE_ID`

## Response

### Success (202 Accepted)
Returns when task is successfully queued or an existing task is found for the same video.

```json
{
  "task_id": "550e8400-e29b-41d4-a716-446655440000",
  "video_id": "dQw4w9WgXcQ",
  "video_url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
  "status": "pending",
  "error_reason": null,
  "created_at": "2025-12-08T23:30:00Z",
  "updated_at": "2025-12-08T23:30:00Z"
}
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

### Error Responses

#### 400 Bad Request - Invalid Request Body
```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "INVALID_REQUEST",
    "message": "Invalid request body. Expected 'video_url' field."
  }
}
```

#### 400 Bad Request - Invalid URL
```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "INVALID_URL",
    "message": "Could not extract video ID from URL. Ensure it's a valid YouTube URL."
  }
}
```

#### 500 Internal Server Error
```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "SERVER_ERROR",
    "message": "Failed to create task."
  }
}
```

## Behavior

### Duplicate Detection
If a task for the same video ID already exists with status `pending`, `downloading`, or `summarizing`, the API returns the existing task instead of creating a new one.

### Background Processing
Once the task is created, a background job is spawned to:
1. Download transcript (status: `downloading`)
2. Summarize transcript (status: `summarizing`)
3. Store results (status: `completed`)
4. Handle errors (status: `failed`)

### Performance Target
- Response time: <500ms for request validation and task creation
- Duplicate detection: <100ms

## Example Usage

### cURL
```bash
curl -X POST http://localhost:8080/api/v1/summarize \
  -H "Content-Type: application/json" \
  -d '{"video_url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ"}'
```

### Swift (URLSession)
```swift
let url = URL(string: "http://localhost:8080/api/v1/summarize")!
var request = URLRequest(url: url)
request.httpMethod = "POST"
request.setValue("application/json", forHTTPHeaderField: "Content-Type")

let body = ["video_url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ"]
request.httpBody = try? JSONEncoder().encode(body)

let task = URLSession.shared.dataTask(with: request) { data, response, error in
    // Handle response
}
task.resume()
```
