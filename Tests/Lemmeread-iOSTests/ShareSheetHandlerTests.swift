import Foundation
import Testing
@testable import Lemmeread_iOS

/// Tests for ShareSheetHandler URL extraction and validation
@Suite struct ShareSheetHandlerTests {
    
    @Test("Extract valid YouTube URL from direct URL")
    func testExtractValidYouTubeURL() throws {
        let url = URL(string: "https://www.youtube.com/watch?v=dQw4w9WgXcQ")!
        let result = ShareSheetHandler.extractYouTubeURL(url)
        #expect(result != nil)
        #expect(result?.absoluteString == url.absoluteString)
    }
    
    @Test("Reject non-YouTube URL")
    func testRejectNonYouTubeURL() throws {
        let url = URL(string: "https://www.example.com")!
        let result = ShareSheetHandler.extractYouTubeURL(url)
        #expect(result == nil)
    }
    
    @Test("Extract YouTube URL from text with multiple URLs")
    func testExtractYouTubeURLFromText() throws {
        let text = "Check out this video https://www.youtube.com/watch?v=dQw4w9WgXcQ and also https://www.example.com"
        let result = ShareSheetHandler.extractYouTubeURLFromText(text)
        #expect(result != nil)
        #expect(result?.absoluteString.contains("youtube.com") == true)
    }
    
    @Test("Reject text with no YouTube URLs")
    func testExtractNoYouTubeURLFromText() throws {
        let text = "This is just plain text with no URLs"
        let result = ShareSheetHandler.extractYouTubeURLFromText(text)
        #expect(result == nil)
    }
    
    @Test("Validate YouTube short URL")
    func testValidateShortYouTubeURL() throws {
        let url = URL(string: "https://youtu.be/dQw4w9WgXcQ")!
        let isValid = ShareSheetHandler.isValidYouTubeURL(url)
        #expect(isValid == true)
    }
    
    @Test("Validate mobile YouTube URL")
    func testValidateMobileYouTubeURL() throws {
        let url = URL(string: "https://m.youtube.com/watch?v=dQw4w9WgXcQ")!
        let isValid = ShareSheetHandler.isValidYouTubeURL(url)
        #expect(isValid == true)
    }
    
    @Test("Reject invalid URL format")
    func testRejectInvalidURLFormat() throws {
        let url = URL(string: "not-a-valid-url")!
        let isValid = ShareSheetHandler.isValidYouTubeURL(url)
        #expect(isValid == false)
    }
    
    @Test("Extract YouTube URL from text with newlines")
    func testExtractYouTubeURLFromMultilineText() throws {
        let text = """
        Here's a great video:
        https://www.youtube.com/watch?v=dQw4w9WgXcQ
        
        Check it out!
        """
        let result = ShareSheetHandler.extractYouTubeURLFromText(text)
        #expect(result != nil)
        #expect(result?.absoluteString.contains("dQw4w9WgXcQ") == true)
    }
}
