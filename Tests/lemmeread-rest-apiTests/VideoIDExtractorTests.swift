import Testing
import Foundation
@testable import lemmeread_rest_api

@Suite("VideoIDExtractor Tests")
struct VideoIDExtractorTests {
    let extractor = VideoIDExtractor()

    @Test("Extract from standard watch URL")
    func testStandardWatchURL() throws {
        let url = "https://www.youtube.com/watch?v=dQw4w9WgXcQ"
        let videoID = try extractor.extractVideoID(from: url)
        #expect(videoID == "dQw4w9WgXcQ")
    }

    @Test("Extract from short YouTube URL")
    func testShortYouTubeURL() throws {
        let url = "https://youtube.com/watch?v=dQw4w9WgXcQ"
        let videoID = try extractor.extractVideoID(from: url)
        #expect(videoID == "dQw4w9WgXcQ")
    }

    @Test("Extract from youtu.be URL")
    func testYoutuBeURL() throws {
        let url = "https://youtu.be/dQw4w9WgXcQ"
        let videoID = try extractor.extractVideoID(from: url)
        #expect(videoID == "dQw4w9WgXcQ")
    }

    @Test("Extract from embed URL")
    func testEmbedURL() throws {
        let url = "https://www.youtube.com/embed/dQw4w9WgXcQ"
        let videoID = try extractor.extractVideoID(from: url)
        #expect(videoID == "dQw4w9WgXcQ")
    }

    @Test("Extract from /v/ URL")
    func testVPathURL() throws {
        let url = "https://www.youtube.com/v/dQw4w9WgXcQ"
        let videoID = try extractor.extractVideoID(from: url)
        #expect(videoID == "dQw4w9WgXcQ")
    }

    @Test("Extract from mobile YouTube URL")
    func testMobileURL() throws {
        let url = "https://m.youtube.com/watch?v=dQw4w9WgXcQ"
        let videoID = try extractor.extractVideoID(from: url)
        #expect(videoID == "dQw4w9WgXcQ")
    }

    @Test("Extract from URL with query parameters")
    func testURLWithQueryParameters() throws {
        let url = "https://www.youtube.com/watch?v=dQw4w9WgXcQ&feature=share"
        let videoID = try extractor.extractVideoID(from: url)
        #expect(videoID == "dQw4w9WgXcQ")
    }

    @Test("Extract from youtu.be URL with share ID")
    func testYoutuBeURLWithShareID() throws {
        let url = "https://youtu.be/dQw4w9WgXcQ?si=abc123def456"
        let videoID = try extractor.extractVideoID(from: url)
        #expect(videoID == "dQw4w9WgXcQ")
    }

    @Test("Throw error for invalid URL")
    func testInvalidURL() {
        let url = "not a valid url"
        #expect(throws: VideoIDExtractionError.self) {
            try extractor.extractVideoID(from: url)
        }
    }

    @Test("Throw error for non-YouTube URL")
    func testNonYouTubeURL() {
        let url = "https://www.example.com/video"
        #expect(throws: VideoIDExtractionError.self) {
            try extractor.extractVideoID(from: url)
        }
    }
}
