# DELETE /api/v1/transcripts/:id - Delete Transcript by Transcript ID

## Endpoint
```
DELETE /api/v1/transcripts/:id
```

## Description
Deletes a transcript by its unique transcript ID. This operation permanently removes the transcript from the database but **preserves the associated task record**.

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
Confirms the transcript was successfully deleted.

**Response Body:**
```json
{
  "success": true,
  "data": {
    "transcriptId": "650e8400-e29b-41d4-a716-446655440001",
    "message": "Transcript deleted successfully"
  },
  "error": null
}
```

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
curl -X DELETE http://localhost:8080/api/v1/transcripts/650e8400-e29b-41d4-a716-446655440001 \
  -H "Accept: application/json"
```

### JavaScript (fetch)
```javascript
const transcriptId = "650e8400-e29b-41d4-a716-446655440001";
const response = await fetch(`http://localhost:8080/api/v1/transcripts/${transcriptId}`, {
  method: 'DELETE'
});
const result = await response.json();

if (result.success) {
  console.log(result.data.message);
} else {
  console.error(`Error: ${result.error.message}`);
}
```

### Swift (URLSession)
```swift
let transcriptId = "650e8400-e29b-41d4-a716-446655440001"
var request = URLRequest(url: URL(string: "http://localhost:8080/api/v1/transcripts/\(transcriptId)")!)
request.httpMethod = "DELETE"

let (data, response) = try await URLSession.shared.data(for: request)
let result = try JSONDecoder().decode(APIResponse<DeleteTranscriptResponse>.self, from: data)

if result.success {
    print(result.data?.message ?? "Transcript deleted")
}
```

## Important Differences vs. Task Deletion

### Transcript Deletion (This Endpoint)
- **What's deleted:** Only the transcript record
- **What's preserved:** The task record remains in the database
- **Use case:** Remove large transcript data while keeping job history

**After deletion:**
```json
// GET /api/v1/jobs/:task_id still returns:
{
  "success": true,
  "data": {
    "task_id": "550e8400-e29b-41d4-a716-446655440000",
    "status": "completed",  // Status unchanged
    ...
  }
}
```

### Task Deletion (`DELETE /api/v1/jobs/:id`)
- **What's deleted:** Task record + associated transcripts (CASCADE)
- **What's preserved:** Nothing
- **Use case:** Complete removal of job and all related data

## Use Cases

### Storage Management
Large transcripts can consume significant database space. Delete transcripts to:
- Reduce database size (transcripts typically 10KB-100KB+ per record)
- Keep task metadata for analytics while removing raw data
- Implement retention policies (e.g., delete transcripts older than 30 days)

### Data Privacy
- Remove transcript content while maintaining job completion records
- Comply with data retention policies
- Clean up sensitive video transcript data

### Testing & Development
- Clean up test data without affecting task history
- Reset transcript data for repeated testing
- Manage database state during development

## Best Practices

1. **Check before deletion:** Verify transcript ID to avoid accidental loss
2. **Backup if needed:** Export transcript data before deletion for archival
3. **Monitor storage:** Use deletion to manage database growth
4. **Preserve task history:** Use this endpoint instead of task deletion to keep job metadata

## Database Schema Reference

```sql
CREATE TABLE transcripts (
    transcript_id TEXT PRIMARY KEY NOT NULL,
    task_id TEXT NOT NULL,
    video_id TEXT NOT NULL,
    raw_transcript TEXT NOT NULL,
    summary TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    FOREIGN KEY (task_id) REFERENCES queued_tasks(task_id) ON DELETE CASCADE
)
```

**Note:** While transcripts have `ON DELETE CASCADE` from tasks, deleting a transcript directly does **not** cascade to delete the task.
