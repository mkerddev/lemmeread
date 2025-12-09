import Foundation
import Testing
@testable import Lemmeread_iOS

/// Tests for URL extensions (YouTube URL validation and ID extraction)
@Suite struct URLExtensionTests {
    
    @Test("Detect valid standard YouTube URL")
    func testValidStandardYouTubeURL() throws {
        let url = URL(string: "https://www.youtube.com/watch?v=dQw4w9WgXcQ")!
        #expect(url.isValidYouTubeURL == true)
    }
    
    @Test("Detect valid YouTube short URL")
    func testValidYouTubeShortURL() throws {
        let url = URL(string: "https://youtu.be/dQw4w9WgXcQ")!
        #expect(url.isValidYouTubeURL == true)
    }
    
    @Test("Detect mobile YouTube URL")
    func testValidMobileYouTubeURL() throws {
        let url = URL(string: "https://m.youtube.com/watch?v=dQw4w9WgXcQ")!
        #expect(url.isValidYouTubeURL == true)
    }
    
    @Test("Reject non-YouTube URL")
    func testRejectNonYouTubeURL() throws {
        let url = URL(string: "https://www.example.com")!
        #expect(url.isValidYouTubeURL == false)
    }
    
    @Test("Reject URL with no host")
    func testRejectURLWithNoHost() throws {
        let url = URL(string: "file:///path/to/file")!
        #expect(url.isValidYouTubeURL == false)
    }
    
    @Test("Extract video ID from standard YouTube URL")
    func testExtractVideoIDFromStandardURL() throws {
        let url = URL(string: "https://www.youtube.com/watch?v=dQw4w9WgXcQ")!
        #expect(url.youtubeVideoID == "dQw4w9WgXcQ")
    }
    
    @Test("Extract video ID from short YouTube URL")
    func testExtractVideoIDFromShortURL() throws {
        let url = URL(string: "https://youtu.be/dQw4w9WgXcQ")!
        #expect(url.youtubeVideoID == "dQw4w9WgXcQ")
    }
    
    @Test("Return nil video ID for non-YouTube URL")
    func testReturnNilVideoIDForNonYouTube() throws {
        let url = URL(string: "https://www.example.com")!
        #expect(url.youtubeVideoID == nil)
    }
    
    @Test("Extract video ID from URL with additional query parameters")
    func testExtractVideoIDFromURLWithParams() throws {
        let url = URL(string: "https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=42s&list=PLx")!
        #expect(url.youtubeVideoID == "dQw4w9WgXcQ")
    }
    
    @Test("Handle YouTube URL with embedded format")
    func testHandleEmbeddedYouTubeURL() throws {
        let url = URL(string: "https://www.youtube.com/embed/dQw4w9WgXcQ")!
        #expect(url.youtubeVideoID == "dQw4w9WgXcQ")
    }
}
