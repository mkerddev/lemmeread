import Foundation

/// Extensions for URL handling and YouTube video URL validation
extension URL {
    /// Checks if the URL is a valid YouTube video URL
    var isValidYouTubeURL: Bool {
        // Check for YouTube domain variants
        let youtubeHosts = [
            "youtube.com",
            "www.youtube.com",
            "youtu.be",
            "www.youtu.be",
            "m.youtube.com",
            "mobile.youtube.com"
        ]

        guard let host = self.host else { return false }

        // Check if host matches any YouTube domain
        let isYouTubeHost = youtubeHosts.contains { youtubeHost in
            host == youtubeHost || host.hasSuffix("." + youtubeHost)
        }

        return isYouTubeHost
    }

    /// Extracts the YouTube video ID from a URL
    /// Handles both full URLs and short links
    var youtubeVideoID: String? {
        // Pattern 1: youtube.com/watch?v=VIDEO_ID
        if self.host?.contains("youtube.com") ?? false {
            // Check for /embed/ format first
            if self.pathComponents.contains("embed"), self.pathComponents.count >= 3 {
                let videoID = self.pathComponents[2]
                if !videoID.isEmpty && videoID != "/" {
                    return videoID
                }
            }
            
            // Check for query parameter format
            if let queryItems = URLComponents(url: self, resolvingAgainstBaseURL: false)?.queryItems {
                return queryItems.first(where: { $0.name == "v" })?.value
            }
        }

        // Pattern 2: youtu.be/VIDEO_ID
        if self.host?.contains("youtu.be") ?? false {
            let videoID = self.lastPathComponent
            if !videoID.isEmpty && videoID != "/" {
                return videoID
            }
        }

        return nil
    }
}

/// String extensions for YouTube URL handling
extension String {
    /// Attempts to convert string to URL and validate as YouTube URL
    var isValidYouTubeURLString: Bool {
        guard let url = URL(string: self) else { return false }
        return url.isValidYouTubeURL
    }

    /// Attempts to extract YouTube video ID from URL string
    var youtubeVideoID: String? {
        guard let url = URL(string: self) else { return nil }
        return url.youtubeVideoID
    }
}
