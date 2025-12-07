# Quickstart Guide: YouTube Transcript Download CLI

**Feature**: `002-video-download` | **Date**: December 7, 2025

This guide provides manual test scenarios to validate the YouTube transcript download feature implementation.

## Prerequisites

Before running these tests, ensure:

1. Python 3 is installed
2. Virtual environment is created and activated:
   ```bash
   python3 -m venv ~/python_envs
   source ~/python_envs/bin/activate
   ```
3. youtube-transcript-api package is installed:
   ```bash
   pip install youtube-transcript-api
   ```
4. Both CLIs are built:
   ```bash
   swift build
   ```

## Test Scenarios

### Scenario 1: Basic Transcript Download (SC-001)

**Objective**: Verify CLI downloads transcript and outputs to stdout within 10 seconds

**Steps**:
```bash
time .build/debug/lemmeread-download-cli X1L1Hd3xfrU
```

**Expected Results**:
- Transcript text is printed to stdout
- Execution completes in <10 seconds
- Exit code is 0

**Success Criteria**: SC-001 validated

---

### Scenario 2: File Output with --output Flag (SC-001a)

**Objective**: Verify --output flag saves transcript to file

**Steps**:
```bash
.build/debug/lemmeread-download-cli X1L1Hd3xfrU --output /tmp/transcript.txt
cat /tmp/transcript.txt
rm /tmp/transcript.txt
```

**Expected Results**:
- No stdout output (silent success)
- File `/tmp/transcript.txt` is created
- File contains the transcript text
- Exit code is 0

**Success Criteria**: SC-001a validated

---

### Scenario 3: Hyphen-Escaped Video ID (SC-002)

**Objective**: Verify CLI handles video IDs starting with hyphen

**Steps**:
```bash
.build/debug/lemmeread-download-cli "\-ib8tHqVKMc"
```

**Expected Results**:
- Video ID is correctly parsed (hyphen not treated as flag)
- Transcript is fetched or appropriate error is shown
- No "unknown argument" error

**Success Criteria**: SC-002 validated

---

### Scenario 4: Package Not Installed (SC-003)

**Objective**: Verify error message when youtube-transcript-api is not available

**Steps**:
```bash
# Temporarily deactivate venv or uninstall package
pip uninstall -y youtube-transcript-api
time .build/debug/lemmeread-download-cli X1L1Hd3xfrU
# Reinstall package
pip install youtube-transcript-api
```

**Expected Results**:
- Error displayed within 1 second
- Error message contains:
  - "Error: Package not installed"
  - "Reason: youtube-transcript-api package is not available"
  - "Suggestion: Install the package: pip install youtube-transcript-api"
- Exit code is 1

**Success Criteria**: SC-003 validated

---

### Scenario 5: Virtual Environment Not Active (SC-006a)

**Objective**: Verify error when virtual environment is not activated

**Steps**:
```bash
# Deactivate virtual environment
deactivate
time .build/debug/lemmeread-download-cli X1L1Hd3xfrU
# Reactivate
source ~/python_envs/bin/activate
```

**Expected Results**:
- Error displayed within 500ms
- Error message contains:
  - "Error: Python virtual environment not active"
  - "Reason: VIRTUAL_ENV not set"
  - "Suggestion: source ~/python_envs/bin/activate"
- Exit code is 1

**Success Criteria**: SC-006a validated

---

### Scenario 6: Invalid Video ID (SC-007)

**Objective**: Verify fast validation error for invalid video IDs

**Steps**:
```bash
time .build/debug/lemmeread-download-cli ""
time .build/debug/lemmeread-download-cli "abc"
time .build/debug/lemmeread-download-cli "invalid@video"
```

**Expected Results**:
- Error returned in <500ms
- Error message contains:
  - "Error: Invalid video ID" or "Missing required argument"
  - Proper validation before API call
- Exit code is 1

**Success Criteria**: SC-007 validated

---

### Scenario 7: Network Timeout (SC-005a)

**Objective**: Verify timeout handling and error message

**Note**: This is difficult to test manually. Can be simulated by:
- Using a slow/unstable network connection
- Testing with a video that has very long transcript

**Steps**:
```bash
# If timeout occurs naturally:
.build/debug/lemmeread-download-cli <video-id>
```

**Expected Results**:
- Request terminates after 10 seconds
- Error message contains:
  - "Error: Request timeout"
  - "Reason: API request exceeded 10 seconds"
  - "Video ID: <video-id>"
  - "Suggestion: Check your internet connection and try again"

**Success Criteria**: SC-005a timeout validation

---

### Scenario 8: Video Without Transcript (SC-008)

**Objective**: Verify error message when video has no captions

**Steps**:
```bash
# Find a video with captions disabled and test with its ID
.build/debug/lemmeread-download-cli <video-without-captions>
```

**Expected Results**:
- Error message contains:
  - "Error: No transcript available"
  - "Reason: Video has captions disabled or not auto-generated"
  - "Video ID: <video-id>"
  - "Suggestion: Enable captions on YouTube or use manual transcription services"
- Exit code is 1

**Success Criteria**: SC-008 validated

---

### Scenario 9: Help Command

**Objective**: Verify help message is displayed correctly

**Steps**:
```bash
.build/debug/lemmeread-download-cli --help
```

**Expected Results**:
- Help text is printed with:
  - Usage instructions
  - All available options documented
  - Examples provided
  - Prerequisites listed
- Exit code is 0

---

### Scenario 10: Architectural Consistency (SC-004)

**Objective**: Verify both CLIs follow the same patterns

**Steps**:
1. Compare CLI structure:
   ```bash
   diff -u Sources/lemmeread-summary-cli/CLI.swift Sources/lemmeread-download-cli/CLI.swift
   ```
2. Verify both CLIs use LemmereadCore components
3. Check error handling patterns match

**Expected Results**:
- Both CLIs have similar structure:
  - Argument parsing in same style
  - Error handling uses LocalizedError
  - Main function organization consistent
  - FileHandler used for file I/O
- Both build without warnings

**Success Criteria**: SC-004 validated

---

## Success Rate Testing (SC-005)

**Objective**: Verify 95% success rate for valid video IDs

**Steps**:
```bash
# Test with 20 known good video IDs
for id in X1L1Hd3xfrU tib8tHqVKMc <add-18-more-IDs>; do
  .build/debug/lemmeread-download-cli "$id" > /dev/null 2>&1
  echo "Video $id: Exit code $?"
done
```

**Expected Results**:
- 19+ out of 20 attempts succeed (exit code 0)
- Failures have clear error messages with suggestions

**Success Criteria**: SC-005 validated

---

## Performance Validation

### Typical Response Time
```bash
for i in {1..5}; do
  time .build/debug/lemmeread-download-cli X1L1Hd3xfrU > /dev/null
done
```

**Expected**: Most requests complete in 2-5 seconds

### Error Response Time
```bash
time .build/debug/lemmeread-download-cli ""
time .build/debug/lemmeread-download-cli "invalid"
```

**Expected**: Validation errors return in <500ms

---

## Cleanup

After testing, you can clean up:
```bash
rm -f /tmp/transcript*.txt
```

## Notes

- Some tests require specific network conditions or video IDs
- Integration tests may fail if YouTube API changes
- Virtual environment must remain active for successful tests
- Test results depend on internet connectivity and API availability
