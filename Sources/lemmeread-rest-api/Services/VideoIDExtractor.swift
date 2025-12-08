import Foundation

/// Errors that can occur during video ID extraction
enum VideoIDExtractionError: Error, CustomStringConvertible {
    case invalidURL
    case videoIDNotFound
    case unsupportedFormat

    var description: String {
        switch self {
        case .invalidURL:
            return "Invalid URL format"
        case .videoIDNotFound:
            return "Could not extract video ID from URL"
        case .unsupportedFormat:
            return "Unsupported YouTube URL format"
        }
    }
}

/// Service for extracting YouTube video IDs from various URL formats
struct VideoIDExtractor: Sendable {
    /// Extract video ID from a YouTube URL
    /// Supports 8 YouTube URL formats:
    /// 1. https://www.youtube.com/watch?v=VIDEO_ID
    /// 2. https://youtube.com/watch?v=VIDEO_ID
    /// 3. https://youtu.be/VIDEO_ID
    /// 4. https://www.youtube.com/embed/VIDEO_ID
    /// 5. https://www.youtube.com/v/VIDEO_ID
    /// 6. https://m.youtube.com/watch?v=VIDEO_ID
    /// 7. https://www.youtube.com/watch?v=VIDEO_ID&feature=share
    /// 8. https://youtu.be/VIDEO_ID?si=SHARE_ID
    func extractVideoID(from urlString: String) throws -> String {
        guard let url = URL(string: urlString) else {
            throw VideoIDExtractionError.invalidURL
        }

        let host = url.host?.lowercased() ?? ""
        let path = url.path

        // Format 1, 2, 6, 7: youtube.com/watch?v=VIDEO_ID
        if host.contains("youtube.com") && path.contains("/watch") {
            if let videoID = extractQueryParameter(from: url, parameter: "v") {
                return videoID
            }
        }

        // Format 3, 8: youtu.be/VIDEO_ID
        if host == "youtu.be" {
            let videoID = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            if !videoID.isEmpty {
                return videoID
            }
        }

        // Format 4: youtube.com/embed/VIDEO_ID
        if host.contains("youtube.com") && path.hasPrefix("/embed/") {
            let videoID = path.replacingOccurrences(of: "/embed/", with: "")
                .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            if !videoID.isEmpty {
                return videoID
            }
        }

        // Format 5: youtube.com/v/VIDEO_ID
        if host.contains("youtube.com") && path.hasPrefix("/v/") {
            let videoID = path.replacingOccurrences(of: "/v/", with: "")
                .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            if !videoID.isEmpty {
                return videoID
            }
        }

        throw VideoIDExtractionError.videoIDNotFound
    }

    /// Extract a query parameter from a URL
    private func extractQueryParameter(from url: URL, parameter: String) -> String? {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let queryItems = components.queryItems else {
            return nil
        }

        return queryItems.first(where: { $0.name == parameter })?.value
    }
}
