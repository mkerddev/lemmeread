import Foundation

/// Handles extraction and validation of YouTube URLs from incoming share actions
struct ShareSheetHandler {
    /// Extracts YouTube URL from shared content
    /// - Parameter URL: The incoming URL from share sheet
    /// - Returns: YouTube URL if valid, nil otherwise
    static func extractYouTubeURL(_ url: URL) -> URL? {
        guard url.isValidYouTubeURL else { return nil }
        return url
    }
    
    /// Extracts YouTube URL from shared text content
    /// - Parameter text: The incoming text from share sheet
    /// - Returns: YouTube URL if valid YouTube URL found in text, nil otherwise
    static func extractYouTubeURLFromText(_ text: String) -> URL? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
            return nil
        }
        
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        
        let matches = detector.matches(in: text, range: range)
        
        for match in matches {
            if let url = match.url, url.isValidYouTubeURL {
                return url
            }
        }
        
        return nil
    }
    
    /// Validates if the URL is a YouTube URL
    /// - Parameter url: URL to validate
    /// - Returns: true if valid YouTube URL, false otherwise
    static func isValidYouTubeURL(_ url: URL) -> Bool {
        return url.isValidYouTubeURL
    }
}
