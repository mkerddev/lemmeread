# Security Policy

## Reporting Security Issues

**Please do not open GitHub issues for security vulnerabilities.** Instead, please report security issues by emailing security@example.com with the following details:

- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

We appreciate your responsible disclosure and will work with you to address security concerns promptly.

## Security Considerations

### No Credentials Required
This project does **not** require any API keys, tokens, or credentials:

- **YouTube Transcripts**: Uses public `youtube-transcript-api` - no API key needed
- **Local Summarization**: Uses macOS-native FoundationModels - no external services
- **Database**: Uses local SQLite - no external credentials

### Data Privacy
- All text summarization happens **locally** on your machine
- No data is sent to external services
- Transcripts are stored in a local SQLite database that is **not tracked in git** (excluded via `.gitignore`)

### Input Validation
- Video IDs are validated with strict regex patterns
- File sizes are limited (1MB max)
- Supported file types are explicitly restricted (.txt, .md, .markdown)
- All subprocess invocations are properly escaped

### Subprocess Safety
The project uses subprocess calls for Python integration. These are:
- Invoked with explicit paths (`/usr/bin/env`)
- Validated with strict input patterns
- Monitored for timeouts (10-second limit)
- Not vulnerable to command injection attacks

## Dependencies
All dependencies are open source and from trusted sources:
- `hummingbird-project/hummingbird` - Open source web framework
- `groue/GRDB.swift` - Open source database wrapper

## Best Practices

When using this project:
1. Keep your Python virtual environment updated
2. Keep `youtube-transcript-api` package up to date: `pip install --upgrade youtube-transcript-api`
3. Review the `.gitignore` before committing - ensure no sensitive files are tracked
4. Never commit database files (*.db, *.sqlite, etc.)
5. Never commit .env files or any configuration with credentials

## Known Limitations

- The project is designed for **local use** - the REST API is bound to `0.0.0.0:8080` without authentication
- When deploying the REST API, add proper authentication and authorization layers
- Database access is not encrypted - suitable only for local/trusted environments
- No rate limiting is implemented on the REST API

## Security Audit

This project has undergone a comprehensive security audit. See `SECURITY_AUDIT.md` for details.
