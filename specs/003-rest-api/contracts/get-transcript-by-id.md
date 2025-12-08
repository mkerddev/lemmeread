# GET /api/v1/transcripts/:id - Retrieve Single Transcript by Transcript ID

## Endpoint
```
GET /api/v1/transcripts/:id
```

## Description
Retrieves a single transcript by its unique transcript ID. Returns the raw YouTube transcript, AI-generated summary, and associated metadata.

## Path Parameters
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `id` | String | Yes | The unique transcript ID (UUID format) |

## Request Headers
```
Accept: application/json
```

## Response

### Success Response (200 OK)
Returns the transcript details wrapped in a standard API response.

**Response Body:**
```json
{
  "success": true,
  "data": {
    "transcript_id": "650e8400-e29b-41d4-a716-446655440001",
    "task_id": "550e8400-e29b-41d4-a716-446655440000",
    "video_id": "dQw4w9WgXcQ",
    "raw_transcript": "Welcome to this video. Today we're going to discuss...",
    "summary": "• Video introduction\n• Main topic discussion\n• Conclusion and call to action",
    "created_at": "2025-12-09T10:32:15Z"
  },
  "error": null
}
```

**Field Descriptions:**
- `transcript_id`: Unique identifier for the transcript
- `task_id`: Reference to the originating summarization job
- `video_id`: YouTube video ID (e.g., `dQw4w9WgXcQ`)
- `raw_transcript`: Complete transcript text from YouTube
- `summary`: AI-generated summary with bullet points
- `created_at`: ISO 8601 timestamp when transcript was stored

### Error Responses

**400 Bad Request** - Invalid request (missing transcript ID)
```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "INVALID_REQUEST",
    "message": "Missing transcript ID in request path"
  }
}
```

**404 Not Found** - Transcript does not exist
```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "NOT_FOUND",
    "message": "Transcript not found"
  }
}
```

## Example Usage

### cURL
```bash
curl -X GET http://localhost:8080/api/v1/transcripts/650e8400-e29b-41d4-a716-446655440001 \
  -H "Accept: application/json"
```

### JavaScript (fetch)
```javascript
const transcriptId = "650e8400-e29b-41d4-a716-446655440001";
const response = await fetch(`http://localhost:8080/api/v1/transcripts/${transcriptId}`);
const result = await response.json();

if (result.success) {
  console.log(`Summary: ${result.data.summary}`);
  console.log(`Raw transcript length: ${result.data.raw_transcript.length} characters`);
} else {
  console.error(`Error: ${result.error.message}`);
}
```

### Swift (URLSession)
```swift
let transcriptId = "650e8400-e29b-41d4-a716-446655440001"
let url = URL(string: "http://localhost:8080/api/v1/transcripts/\(transcriptId)")!

let (data, response) = try await URLSession.shared.data(from: url)
let result = try JSONDecoder().decode(APIResponse<Transcript>.self, from: data)

if result.success, let transcript = result.data {
    print("Summary: \(transcript.summary)")
}
```

## Response Size Considerations

### Large Transcripts
Some YouTube videos have very long transcripts (30,000+ characters). Be aware of:
- **Network bandwidth**: Large responses may take time to transfer
- **Memory usage**: Client applications should handle large strings efficiently
- **UI rendering**: Consider pagination or truncation for display

### Recommended Practices
- **Pagination alternative**: Use `GET /api/v1/transcripts` to list all transcripts with metadata only
- **Caching**: Cache transcript data on the client to reduce repeated requests
- **Compression**: Enable HTTP compression (gzip) on the server for large responses

## Notes
- Transcript IDs are UUIDs generated when a summarization job completes
- To get all transcripts, use `GET /api/v1/transcripts` instead
- To find a transcript by task ID, use the list endpoint and filter by `task_id`
- Transcripts are immutable once created (no update endpoint exists)
- Delete transcripts via `DELETE /api/v1/transcripts/:id`
