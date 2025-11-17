import XCTest
@testable import FMLogger

final class WriterTests: XCTestCase {
    
    func testConsoleWriter() {
        let writer = ConsoleWriter(enableColors: false)
        
        let expectation = XCTestExpectation(description: "Console writer")
        
        Task {
            try? await writer.write("Test console message", level: .info)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testConsoleWriterWithColors() {
        let writer = ConsoleWriter(enableColors: true)
        
        let expectation = XCTestExpectation(description: "Console writer with colors")
        
        Task {
            try? await writer.write("Test colored message", level: .error)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testFileWriter() throws {
        let tempDir = FileManager.default.temporaryDirectory
        let logFile = tempDir.appendingPathComponent("test_log.txt")
        
        // Clean up any existing file
        try? FileManager.default.removeItem(at: logFile)
        
        let writer = FileWriter(fileURL: logFile, maxFileSize: 1024, maxFileCount: 3)
        
        let expectation = XCTestExpectation(description: "File writer")
        
        Task {
            do {
                try await writer.write("Test file message 1", level: .info)
                try await writer.write("Test file message 2", level: .warning)
                try await writer.write("Test file message 3", level: .error)
                expectation.fulfill()
            } catch {
                XCTFail("File writing failed: \(error)")
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 2.0)
        
        // Verify file was created and contains content
        XCTAssertTrue(FileManager.default.fileExists(atPath: logFile.path))
        
        let content = try String(contentsOf: logFile)
        XCTAssertTrue(content.contains("Test file message 1"))
        XCTAssertTrue(content.contains("Test file message 2"))
        XCTAssertTrue(content.contains("Test file message 3"))
        
        // Clean up
        try? FileManager.default.removeItem(at: logFile)
    }
    
    func testFileWriterFlush() throws {
        let tempDir = FileManager.default.temporaryDirectory
        let logFile = tempDir.appendingPathComponent("test_flush_log.txt")
        
        // Clean up any existing file
        try? FileManager.default.removeItem(at: logFile)
        
        let writer = FileWriter(fileURL: logFile)
        
        let expectation = XCTestExpectation(description: "File writer flush")
        
        Task {
            do {
                try await writer.write("Test flush message", level: .info)
                try await writer.flush()
                expectation.fulfill()
            } catch {
                XCTFail("File flush failed: \(error)")
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 2.0)
        
        // Verify file was created and contains content
        XCTAssertTrue(FileManager.default.fileExists(atPath: logFile.path))
        
        let content = try String(contentsOf: logFile)
        XCTAssertTrue(content.contains("Test flush message"))
        
        // Clean up
        try? FileManager.default.removeItem(at: logFile)
    }
    
    #if os(iOS) || os(macOS) || os(tvOS) || os(watchOS)
    func testOSLogWriter() {
        let writer = OSLogWriter(subsystem: "com.fmlogger.test", category: "test")
        
        let expectation = XCTestExpectation(description: "OSLog writer")
        
        Task {
            try? await writer.write("Test OSLog message", level: .info)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    #endif
    
    func testMultipleWriters() {
        let tempDir = FileManager.default.temporaryDirectory
        let logFile = tempDir.appendingPathComponent("test_multi_log.txt")
        
        // Clean up any existing file
        try? FileManager.default.removeItem(at: logFile)
        
        let consoleWriter = ConsoleWriter(enableColors: false)
        let fileWriter = FileWriter(fileURL: logFile)
        
        let expectation = XCTestExpectation(description: "Multiple writers")
        
        Task {
            do {
                try await consoleWriter.write("Test console message", level: .info)
                try await fileWriter.write("Test file message", level: .info)
                expectation.fulfill()
            } catch {
                XCTFail("Multiple writers failed: \(error)")
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 2.0)
        
        // Verify file was created and contains content
        XCTAssertTrue(FileManager.default.fileExists(atPath: logFile.path))
        
        let content = try? String(contentsOf: logFile)
        XCTAssertTrue(content?.contains("Test file message") ?? false)
        
        // Clean up
        try? FileManager.default.removeItem(at: logFile)
    }
    
    func testWriterErrorHandling() {
        // Test with invalid file URL to trigger error
        let invalidURL = URL(fileURLWithPath: "/invalid/path/that/does/not/exist/log.txt")
        let writer = FileWriter(fileURL: invalidURL)
        
        let expectation = XCTestExpectation(description: "Writer error handling")
        
        Task {
            do {
                try await writer.write("This should fail", level: .info)
                XCTFail("Should have thrown an error")
            } catch {
                // Expected error
                XCTAssertNotNil(error)
            }
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 2.0)
    }
}