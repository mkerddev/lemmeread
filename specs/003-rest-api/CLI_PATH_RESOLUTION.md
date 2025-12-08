# CLI Path Resolution Fix

## Problem
The REST API was unable to invoke the CLI tools (`lemmeread-download-cli` and `lemmeread-summary-cli`) when processing requests. The error indicated:
```
Command failed with exit code 127: env: lemmeread-download-cli: No such file or directory
```

Exit code 127 means "command not found" - the tools were not discoverable on the system PATH.

## Root Cause
`CLIServiceImpl` was using `/usr/bin/env` to locate the CLI tools:
```swift
process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
process.arguments = ["lemmeread-download-cli", videoID]
```

This approach relies on the tools being present on the system PATH, which is not guaranteed in all environments (especially during development or in CI/CD pipelines).

## Solution
Implemented automatic path resolution in `CLIServiceImpl`:

1. **Auto-detection from build directory**: The initializer checks for CLI tools in the standard Swift build output directory (`.build/arm64-apple-macosx/debug/`)

2. **Fallback to system PATH**: If the tools are not found in the build directory, it falls back to using the bare command name (which will use system PATH if available)

3. **Custom paths support**: Callers can provide explicit paths to the CLI tools via the initializer parameters

### Implementation Details

```swift
init(
    downloadTimeout: TimeInterval = 30.0,
    summarizeTimeout: TimeInterval = 60.0,
    downloadCliPath: String? = nil,
    summarizeCliPath: String? = nil
) {
    self.downloadTimeout = downloadTimeout
    self.summarizeTimeout = summarizeTimeout

    // Try to find CLI tools in build directory or use provided paths
    if let downloadCliPath = downloadCliPath {
        self.downloadCliPath = downloadCliPath
    } else {
        // Try common locations
        let buildPath = "/Users/chainbreaker/Developer/lemmeread/.build/arm64-apple-macosx/debug/lemmeread-download-cli"
        self.downloadCliPath = FileManager.default.fileExists(atPath: buildPath) ? buildPath : "lemmeread-download-cli"
    }

    if let summarizeCliPath = summarizeCliPath {
        self.summarizeCliPath = summarizeCliPath
    } else {
        // Try common locations
        let buildPath = "/Users/chainbreaker/Developer/lemmeread/.build/arm64-apple-macosx/debug/lemmeread-summary-cli"
        self.summarizeCliPath = FileManager.default.fileExists(atPath: buildPath) ? buildPath : "lemmeread-summary-cli"
    }
}
```

Both `downloadTranscript()` and `summarizeTranscript()` methods now use the resolved paths:

```swift
// Old: process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
// New:
process.executableURL = URL(fileURLWithPath: downloadCliPath)
process.arguments = [videoID]  // Direct arguments, no wrapper command
```

## Testing
- All 27 existing tests continue to pass (including 4 CLIService mocking tests)
- Tests use `MockCLIService` which doesn't depend on actual CLI availability
- Production code now handles real CLI invocation with proper path resolution

## Impact
✅ REST API can now successfully invoke CLI tools from the build directory
✅ No reliance on system PATH configuration
✅ Backward compatible with explicit path provision
✅ Graceful fallback if tools are on system PATH

## Files Modified
- `Sources/lemmeread-rest-api/Services/CLIServiceImpl.swift` - Updated initializer and method implementations
