import XCTest
@testable import FMLogger

final class LogLevelTests: XCTestCase {
    
    func testLogLevelSeverity() {
        XCTAssertEqual(LogLevel.debug.severity, 0)
        XCTAssertEqual(LogLevel.info.severity, 1)
        XCTAssertEqual(LogLevel.warning.severity, 2)
        XCTAssertEqual(LogLevel.error.severity, 3)
        XCTAssertEqual(LogLevel.critical.severity, 4)
    }
    
    func testLogLevelComparison() {
        XCTAssertTrue(LogLevel.debug < LogLevel.info)
        XCTAssertTrue(LogLevel.info < LogLevel.warning)
        XCTAssertTrue(LogLevel.warning < LogLevel.error)
        XCTAssertTrue(LogLevel.error < LogLevel.critical)
        
        XCTAssertFalse(LogLevel.critical < LogLevel.debug)
        XCTAssertFalse(LogLevel.error < LogLevel.warning)
    }
    
    func testLogLevelRawValue() {
        XCTAssertEqual(LogLevel.debug.rawValue, "DEBUG")
        XCTAssertEqual(LogLevel.info.rawValue, "INFO")
        XCTAssertEqual(LogLevel.warning.rawValue, "WARNING")
        XCTAssertEqual(LogLevel.error.rawValue, "ERROR")
        XCTAssertEqual(LogLevel.critical.rawValue, "CRITICAL")
    }
    
    func testLogLevelOSLogType() {
        #if os(iOS) || os(macOS) || os(tvOS) || os(watchOS)
        XCTAssertEqual(LogLevel.debug.osLogType, .debug)
        XCTAssertEqual(LogLevel.info.osLogType, .info)
        XCTAssertEqual(LogLevel.warning.osLogType, .default)
        XCTAssertEqual(LogLevel.error.osLogType, .error)
        XCTAssertEqual(LogLevel.critical.osLogType, .error)
        #endif
    }
    
    func testLogLevelCaseIterable() {
        let allLevels = LogLevel.allCases
        XCTAssertEqual(allLevels.count, 5)
        XCTAssertTrue(allLevels.contains(.debug))
        XCTAssertTrue(allLevels.contains(.info))
        XCTAssertTrue(allLevels.contains(.warning))
        XCTAssertTrue(allLevels.contains(.error))
        XCTAssertTrue(allLevels.contains(.critical))
    }
}