# GET /api/v1/transcripts/{jobId}

**Purpose**: Retrieve transcript for a completed job

## Request

**Method**: `GET`
**Endpoint**: `/api/v1/transcripts/{jobId}`
**Content-Type**: N/A (no request body)

**URL Parameters**:
- `jobId` (string, required): Job identifier

## Response

### Success Response (200 OK)

```json
{
    "jobId": "job-uuid-12345",
    "text": "This is the full transcript text from the YouTube video. It contains all the spoken content extracted from the video's captions or auto-generated subtitles.",
    "wordCount": 1247
}
```

**Fields**:
- `jobId` (string): Job identifier (matches request parameter)
- `text` (string): Full transcript text
- `wordCount` (integer): Number of words in transcript

### Error Responses

#### 404 Not Found

```json
{
    "error": "not_found",
    "message": "Transcript not found for job"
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
    "message": "Failed to retrieve transcript"
}
```

## Examples

### cURL Example

```bash
curl -X GET http://localhost:8080/api/v1/transcripts/job-uuid-12345
```

### Swift Example

```swift
let apiClient = URLSessionAPIClient()
let transcript: Transcript = try await apiClient.get("/api/v1/transcripts/job-uuid-12345")
print("Transcript length: \(transcript.wordCount) words")
```

## Notes

- Only available for jobs with `Completed` status
- Transcript is generated from YouTube's caption data
- Word count useful for displaying metadata to user
- Large transcripts (10,000+ words) may take longer to transfer
- Client should handle long text display with scrolling
