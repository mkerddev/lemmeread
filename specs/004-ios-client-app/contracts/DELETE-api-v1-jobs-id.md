# DELETE /api/v1/jobs/{id}

**Purpose**: Delete a specific job by ID

## Request

**Method**: `DELETE`
**Endpoint**: `/api/v1/jobs/{id}`
**Content-Type**: N/A (no request body)

**URL Parameters**:
- `id` (string, required): Job identifier to delete

## Response

### Success Response (200 OK or 204 No Content)

**200 OK**:
```json
{
    "message": "Job deleted successfully"
}
```

**204 No Content**: Empty response body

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
    "message": "Failed to delete job"
}
```

## Examples

### cURL Example

```bash
curl -X DELETE http://localhost:8080/api/v1/jobs/job-uuid-12345
```

### Swift Example

```swift
let apiClient = URLSessionAPIClient()
try await apiClient.delete("/api/v1/jobs/job-uuid-12345")
print("Job deleted successfully")
```

## Notes

- Deletes job and associated transcript/summary data
- Idempotent: Deleting non-existent job may return 404 or succeed silently
- Client should remove job from local state after successful deletion
- Cannot be undone
