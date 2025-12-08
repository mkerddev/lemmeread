# DELETE /api/v1/jobs/:id - Delete Job by Task ID

## Endpoint
```
DELETE /api/v1/jobs/:id
```

## Description
Deletes a queued job (task) by its unique task ID. This operation will permanently remove the task from the database. Note that due to the foreign key constraint with `ON DELETE CASCADE`, deleting a task will also automatically delete any associated transcripts.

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
Confirms the task was successfully deleted.

**Response Body:**
```json
{
  "success": true,
  "data": {
    "taskId": "550e8400-e29b-41d4-a716-446655440000",
    "message": "Task deleted successfully"
  },
  "error": null
}
```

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
curl -X DELETE http://localhost:8080/api/v1/jobs/550e8400-e29b-41d4-a716-446655440000 \
  -H "Accept: application/json"
```

### JavaScript (fetch)
```javascript
const taskId = "550e8400-e29b-41d4-a716-446655440000";
const response = await fetch(`http://localhost:8080/api/v1/jobs/${taskId}`, {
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
let taskId = "550e8400-e29b-41d4-a716-446655440000"
var request = URLRequest(url: URL(string: "http://localhost:8080/api/v1/jobs/\(taskId)")!)
request.httpMethod = "DELETE"

let (data, response) = try await URLSession.shared.data(for: request)
let result = try JSONDecoder().decode(APIResponse<DeleteResponse>.self, from: data)

if result.success {
    print(result.data?.message ?? "Task deleted")
}
```

## Important Notes

### Cascade Deletion
⚠️ **Warning:** Deleting a task will automatically delete all associated transcripts due to the database foreign key constraint (`ON DELETE CASCADE`). This operation is **irreversible**.

**Database Schema:**
```sql
CREATE TABLE transcripts (
    transcript_id TEXT PRIMARY KEY NOT NULL,
    task_id TEXT NOT NULL,
    ...
    FOREIGN KEY (task_id) REFERENCES queued_tasks(task_id) ON DELETE CASCADE
)
```

### Use Cases
- Clean up completed or failed tasks
- Remove test data
- Manage database storage (especially for large transcript datasets)

### Best Practices
- **Before deletion:** Consider backing up transcripts if needed
- **Check task status:** Ensure the task is not currently processing (`downloading` or `summarizing` status)
- **Verify task ID:** Double-check the task ID to avoid accidental deletion

### Alternative Approach
If you only want to remove the transcript but keep the task record:
1. Use `DELETE /api/v1/transcripts/:transcript_id` instead
2. The task record will remain, allowing you to track job history
