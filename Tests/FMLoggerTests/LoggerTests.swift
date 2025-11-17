import XCTest
@testable import FMLogger

final class LoggerTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        // Reset to default configuration before each test
        FMLogger.shared.updateConfiguration(.development)
    }
    
    func testSharedInstance() {
        let logger1 = FMLogger.shared
        let logger2 = FMLogger.shared
        XCTAssertTrue(logger1 === logger2, "FMLogger.shared should return the same instance")
    }
    
    func testBasicLogging() {
        // This test verifies that logging methods don't crash
        FMLogger.shared.logDebug("Debug message", category: "test")
        FMLogger.shared.logInfo("Info message", category: "test")
        FMLogger.shared.logWarning("Warning message", category: "test")
        FMLogger.shared.logError("Error message", category: "test")
        FMLogger.shared.logCritical("Critical message", category: "test")
    }
    
    func testLoggingWithMetadata() {
        let metadata: [String: Any] = [
            "userId": "12345",
            "action": "login",
            "timestamp": Date().timeIntervalSince1970
        ]
        
        FMLogger.shared.logInfo("User action", category: "test", metadata: metadata)
    }
    
    func testConfigurationUpdate() {
        let initialConfig = FMLogger.shared.configuration
        let newConfig = LoggerConfiguration(
            destinations: [.console],
            minLevel: .error,
            enableSecurityLogging: true,
            enablePerformanceLogging: false
        )
        
        FMLogger.shared.updateConfiguration(newConfig)
        
        let updatedConfig = FMLogger.shared.configuration
        XCTAssertEqual(updatedConfig.minLevel, .error)
        XCTAssertEqual(updatedConfig.destinations.count, 1)
    }
    
    func testLogLevelFiltering() {
        // Set minimum level to warning
        let warningConfig = LoggerConfiguration(
            destinations: [.console],
            minLevel: .warning,
            enableSecurityLogging: true,
            enablePerformanceLogging: false
        )
        
        FMLogger.shared.updateConfiguration(warningConfig)
        
        // These should be filtered out
        FMLogger.shared.logDebug("This should not appear", category: "test")
        FMLogger.shared.logInfo("This should not appear", category: "test")
        
        // These should appear
        FMLogger.shared.logWarning("This should appear", category: "test")
        FMLogger.shared.logError("This should appear", category: "test")
        FMLogger.shared.logCritical("This should appear", category: "test")
    }
    
    func testNetworkLogging() {
        FMLogger.shared.logNetworkRequest("https://api.example.com/users", method: "GET", headers: ["Authorization": "Bearer token"])
        FMLogger.shared.logNetworkResponse("https://api.example.com/users", statusCode: 200, responseTime: 0.245)
    }
    
    func testMemoryLogging() {
        FMLogger.shared.logMemoryUsage(45.2)
    }
    
    func testCacheLogging() {
        FMLogger.shared.logCacheOperation("set", key: "test_key", size: 1024)
        FMLogger.shared.logCacheOperation("get", key: "test_key")
        FMLogger.shared.logCacheOperation("delete", key: "test_key")
    }
    
    func testAsyncLogging() {
        let expectation = XCTestExpectation(description: "Async logging")
        
        Task {
            FMLogger.shared.logInfo("Async log message", category: "test")
            try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testFlush() {
        let expectation = XCTestExpectation(description: "Flush logs")
        
        Task {
            FMLogger.shared.logInfo("Message before flush", category: "test")
            await FMLogger.shared.flush()
            FMLogger.shared.logInfo("Message after flush", category: "test")
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testDevelopmentConfiguration() {
        let devConfig = LoggerConfiguration.development
        XCTAssertEqual(devConfig.minLevel, .debug)
        XCTAssertEqual(devConfig.destinations.count, 1)
        XCTAssertTrue(devConfig.enableConsoleColors)
        XCTAssertTrue(devConfig.enableSecurityLogging)
        XCTAssertTrue(devConfig.enablePerformanceLogging)
    }
    
    func testProductionConfiguration() {
        let prodConfig = LoggerConfiguration.production
        XCTAssertEqual(prodConfig.minLevel, .warning)
        XCTAssertEqual(prodConfig.destinations.count, 1)
        XCTAssertFalse(prodConfig.enableConsoleColors)
        XCTAssertTrue(prodConfig.enableSecurityLogging)
        XCTAssertFalse(prodConfig.enablePerformanceLogging)
    }
    
    func testTestingConfiguration() {
        let testConfig = LoggerConfiguration.testing
        XCTAssertEqual(testConfig.minLevel, .critical)
        XCTAssertEqual(testConfig.destinations.count, 0)
        XCTAssertFalse(testConfig.enableSecurityLogging)
        XCTAssertFalse(testConfig.enablePerformanceLogging)
    }
}