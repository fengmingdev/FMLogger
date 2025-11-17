import XCTest
@testable import FMLogger

final class FormatterTests: XCTestCase {
    
    var formatter: FMLogFormatter!
    
    override func setUp() {
        super.setUp()
        formatter = FMLogFormatter()
    }
    
    func testBasicFormatting() {
        let logEntry = LogEntry(
            level: .info,
            category: "test",
            message: "Test message",
            file: "/path/to/TestFile.swift",
            function: "testFunction",
            line: 42
        )
        
        let formatted = formatter.format(logEntry: logEntry)
        
        XCTAssertTrue(formatted.contains("[INFO]"))
        XCTAssertTrue(formatted.contains("[test]"))
        XCTAssertTrue(formatted.contains("Test message"))
        XCTAssertTrue(formatted.contains("TestFile.swift:42"))
    }
    
    func testFormattingWithMetadata() {
        let metadata: [String: Any] = [
            "userId": "12345",
            "action": "login"
        ]
        
        let logEntry = LogEntry(
            level: .info,
            category: "user",
            message: "User action",
            metadata: metadata,
            file: "TestFile.swift",
            function: "testFunction",
            line: 42
        )
        
        let formatted = formatter.format(logEntry: logEntry)
        
        XCTAssertTrue(formatted.contains("userId=\"12345\""))
        XCTAssertTrue(formatted.contains("action=\"login\""))
    }
    
    func testURLSanitizationRule() {
        let rule = URLSanitizationRule()
        
        let originalURL = "https://user:password@example.com/path?token=secret123&api_key=abc123"
        let sanitized = rule.apply(to: originalURL)
        
        XCTAssertTrue(sanitized.contains("***"))
        XCTAssertFalse(sanitized.contains("password"))
        XCTAssertFalse(sanitized.contains("secret123"))
        XCTAssertFalse(sanitized.contains("abc123"))
    }
    
    func testTokenSanitizationRule() {
        let rule = TokenSanitizationRule()
        
        let originalText = "Authorization: Bearer secret-token-12345"
        let sanitized = rule.apply(to: originalText)
        
        XCTAssertTrue(sanitized.contains("***"))
        XCTAssertFalse(sanitized.contains("secret-token-12345"))
    }
    
    func testPasswordSanitizationRule() {
        let rule = PasswordSanitizationRule()
        
        let originalText = "password=userpassword123"
        let sanitized = rule.apply(to: originalText)
        
        XCTAssertTrue(sanitized.contains("***"))
        XCTAssertFalse(sanitized.contains("userpassword123"))
    }
    
    func testMetadataSanitization() {
        let metadata: [String: Any] = [
            "url": "https://user:password@example.com/path",
            "token": "Bearer secret-token-12345",
            "password": "password=userpassword123",
            "normal": "normal-value"
        ]
        
        let sanitized = formatter.sanitizeMetadata(metadata)
        
        XCTAssertNotNil(sanitized)
        // URL should be sanitized (password removed)
        let sanitizedURL = sanitized!["url"] as! String
        XCTAssertFalse(sanitizedURL.contains("password"))
        // Token should be sanitized
        let sanitizedToken = sanitized!["token"] as! String
        XCTAssertTrue(sanitizedToken.contains("***"))
        // Password should be sanitized
        let sanitizedPassword = sanitized!["password"] as! String
        XCTAssertTrue(sanitizedPassword.contains("***"))
        // Normal value should remain unchanged
        XCTAssertEqual(sanitized!["normal"] as! String, "normal-value")
    }
    
    func testNestedMetadataSanitization() {
        let nestedMetadata: [String: Any] = [
            "user": [
                "url": "https://user:password@example.com/path",
                "token": "Bearer secret-token-12345"
            ],
            "normal": "normal-value"
        ]
        
        let sanitized = formatter.sanitizeMetadata(nestedMetadata)
        
        XCTAssertNotNil(sanitized)
        let userDict = sanitized!["user"] as! [String: Any]
        // URL should be sanitized (password removed)
        let sanitizedURL = userDict["url"] as! String
        XCTAssertFalse(sanitizedURL.contains("password"))
        // Token should be sanitized
        let sanitizedToken = userDict["token"] as! String
        XCTAssertTrue(sanitizedToken.contains("***"))
        XCTAssertEqual(sanitized!["normal"] as! String, "normal-value")
    }
    
    func testDateFormatting() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let testDate = Date()
        
        let logEntry = LogEntry(
            timestamp: testDate,
            level: .info,
            category: "test",
            message: "Test message",
            file: "TestFile.swift",
            function: "testFunction",
            line: 42
        )
        
        let formatted = formatter.format(logEntry: logEntry)
        let expectedDateString = dateFormatter.string(from: testDate)
        
        XCTAssertTrue(formatted.contains(expectedDateString))
    }
    
    func testAllLogLevelsFormatting() {
        let levels: [LogLevel] = [.debug, .info, .warning, .error, .critical]
        
        for level in levels {
            let logEntry = LogEntry(
                level: level,
                category: "test",
                message: "Test \(level.rawValue) message",
                file: "TestFile.swift",
                function: "testFunction",
                line: 42
            )
            
            let formatted = formatter.format(logEntry: logEntry)
            XCTAssertTrue(formatted.contains("[\(level.rawValue)]"))
            XCTAssertTrue(formatted.contains("Test \(level.rawValue) message"))
        }
    }
}