import XCTest
@testable import FMLogger
@testable import FMLoggerSecurity

final class SecurityLoggerTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        // Reset to development configuration for testing
        FMLogger.shared.updateConfiguration(.development)
    }
    
    func testSharedInstance() {
        let logger1 = SecurityLogger.shared
        let logger2 = SecurityLogger.shared
        XCTAssertTrue(logger1 === logger2, "SecurityLogger.shared should return the same instance")
    }
    
    func testInputValidationFailed() {
        // This test verifies that the method doesn't crash
        SecurityLogger.shared.logInputValidationFailed(reason: "Invalid email format", input: "invalid-email")
    }
    
    func testUnsafeURL() {
        SecurityLogger.shared.logUnsafeURL(url: "https://malicious-site.com/attack.php", reason: "Blacklisted domain")
    }
    
    func testDataTooLarge() {
        SecurityLogger.shared.logDataTooLarge(actualSize: 15_000_000, maxSize: 5_000_000)
    }
    
    func testSuspiciousActivity() {
        SecurityLogger.shared.logSuspiciousActivity(activity: "Multiple failed login attempts", details: ["attempts": 5, "timeWindow": 60])
    }
    
    func testAuthenticationFailure() {
        SecurityLogger.shared.logAuthenticationFailure(reason: "Invalid credentials", username: "admin")
    }
    
    func testAuthorizationFailure() {
        SecurityLogger.shared.logAuthorizationFailure(reason: "Insufficient permissions", userId: "user123", resource: "/admin/settings")
    }
    
    func testRateLimitExceeded() {
        SecurityLogger.shared.logRateLimitExceeded(endpoint: "/api/login", limit: 5, window: 60, identifier: "192.168.1.1")
    }
    
    func testInvalidToken() {
        SecurityLogger.shared.logInvalidToken(token: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.invalid.token", reason: "Token expired")
    }
    
    func testCSRFAttempt() {
        SecurityLogger.shared.logCSRFAttempt(endpoint: "/api/transfer", token: "invalid-csrf-token")
    }
    
    func testSQLInjectionAttempt() {
        SecurityLogger.shared.logSQLInjectionAttempt(input: "'; DROP TABLE users; --", pattern: "SQL injection pattern detected")
    }
    
    func testXSSAttempt() {
        SecurityLogger.shared.logXSSAttempt(input: "<script>alert('XSS')</script>", pattern: "XSS pattern detected")
    }
    
    func testFileUploadAttempt() {
        SecurityLogger.shared.logFileUploadAttempt(filename: "malicious.php", size: 1024, allowedTypes: ["jpg", "png", "gif"], actualType: "php")
    }
    
    func testBruteForceAttempt() {
        SecurityLogger.shared.logBruteForceAttempt(identifier: "192.168.1.1", attempts: 50, timeWindow: 300)
    }
    
    func testSensitiveDataSanitization() {
        // Test that sensitive data is properly sanitized in logs
        let sensitiveURL = "https://user:password@example.com/path?token=secret123&api_key=abc123"
        let sensitiveToken = "Bearer secret-api-token-12345"
        let sensitivePassword = "userpassword123"
        
        SecurityLogger.shared.logUnsafeURL(url: sensitiveURL, reason: "Testing sanitization")
        SecurityLogger.shared.logInvalidToken(token: sensitiveToken, reason: "Testing sanitization")
        
        // Test with metadata containing sensitive data
        SecurityLogger.shared.logSuspiciousActivity(activity: "Test activity", details: [
            "url": sensitiveURL,
            "token": sensitiveToken,
            "password": sensitivePassword,
            "normal": "normal-value"
        ])
    }
    
    func testMultipleSecurityEvents() {
        // Test logging multiple security events in sequence
        SecurityLogger.shared.logAuthenticationFailure(reason: "Invalid password", username: "user1")
        SecurityLogger.shared.logAuthorizationFailure(reason: "Insufficient permissions", userId: "user1", resource: "/admin")
        SecurityLogger.shared.logRateLimitExceeded(endpoint: "/api/login", limit: 3, window: 60, identifier: "user1")
        SecurityLogger.shared.logBruteForceAttempt(identifier: "user1", attempts: 10, timeWindow: 60)
    }
    
    func testSecurityEventsWithNilValues() {
        // Test methods with optional parameters set to nil
        SecurityLogger.shared.logInputValidationFailed(reason: "Missing required field", input: nil)
        SecurityLogger.shared.logSuspiciousActivity(activity: "Test activity", details: nil)
        SecurityLogger.shared.logAuthenticationFailure(reason: "Unknown error", username: nil)
        SecurityLogger.shared.logAuthorizationFailure(reason: "Unknown error", userId: nil, resource: nil)
        SecurityLogger.shared.logRateLimitExceeded(endpoint: "/api/test", limit: 5, window: 60, identifier: nil)
        SecurityLogger.shared.logCSRFAttempt(endpoint: "/api/test", token: nil)
    }
}