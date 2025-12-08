# API Contract: GET /api/v1/transcripts

## Endpoint
`GET /api/v1/transcripts`

## Description
Retrieve all completed video transcripts with their summaries, raw transcript text, and metadata.

## Request

### Headers
None required

### Query Parameters
None

## Response

### Success (200 OK)
Returns an array of all completed transcripts.

```json
[
  {
    "transcript_id": "770g0622-g4bd-63f6-c938-668877662222",
    "task_id": "550e8400-e29b-41d4-a716-446655440000",
    "video_id": "dQw4w9WgXcQ",
    "raw_transcript": "[00:00] Welcome to the video...\n[00:05] This is the full transcript...",
    "summary": "• Main point 1\n• Main point 2\n• Conclusion",
    "created_at": "2025-12-08T23:26:30Z"
  },
  {
    "transcript_id": "881h1733-h5ce-74g7-d049-779988773333",
    "task_id": "660f9511-f3ac-52e5-b827-557766551111",
    "video_id": "anotherVideoID",
    "raw_transcript": "[00:00] Another video transcript...",
    "summary": "• Summary point 1\n• Summary point 2",
    "created_at": "2025-12-08T23:28:00Z"
  }
]
```

### Empty Response (200 OK)
When no transcripts exist:

```json
[]
```

### Response Fields
| Field | Type | Description |
|-------|------|-------------|
| `transcript_id` | string (UUID) | Unique identifier for the transcript |
| `task_id` | string (UUID) | Associated task ID (foreign key to jobs) |
| `video_id` | string | YouTube video ID |
| `raw_transcript` | string | Full downloaded transcript text |
| `summary` | string | AI-generated summary |
| `created_at` | string (ISO8601) | Transcript creation timestamp |

## Behavior

### Ordering
Transcripts are returned in database order (typically creation order).

### Performance Target
- Response time: <2 seconds for up to 10,000 transcripts
- Pagination: Not implemented in MVP (all transcripts returned)

### Data Size Considerations
- `raw_transcript` can be large (several KB for long videos)
- Clients should handle streaming or chunked responses for efficiency
- Consider implementing pagination in future versions for large datasets

### Use Case
Clients can retrieve all completed transcripts to:
- Display summary history
- Search through completed work
- Export or backup transcripts

## Example Usage

### cURL
```bash
curl http://localhost:8080/api/v1/transcripts
```

### Swift (URLSession)
```swift
let url = URL(string: "http://localhost:8080/api/v1/transcripts")!
let task = URLSession.shared.dataTask(with: url) { data, response, error in
    guard let data = data else { return }
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let transcripts = try? decoder.decode([Transcript].self, from: data)
}
task.resume()
```

### Filtering by Task ID (Future Enhancement)
In future versions, consider adding query parameters:
```
GET /api/v1/transcripts?task_id=550e8400-e29b-41d4-a716-446655440000
```
