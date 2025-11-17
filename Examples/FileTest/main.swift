import Foundation
import FMLogger
import FMLoggerSecurity

// Simple test to verify file logging works
let tempDir = FileManager.default.temporaryDirectory
let logFile = tempDir.appendingPathComponent("test_fmlogger.log")

print("Testing FMLogger with file output to: \(logFile.path)")

// Configure file logging
let fileConfig = LoggerConfiguration(
    destinations: [.file(logFile)],
    minLevel: .debug,
    enableSecurityLogging: true,
    enablePerformanceLogging: true
)

FMLogger.shared.updateConfiguration(fileConfig)

// Test basic logging
FMLogger.shared.logInfo("FMLogger file test started", category: "test")
FMLogger.shared.logDebug("Debug message to file", category: "test")
FMLogger.shared.logWarning("Warning message to file", category: "test")
FMLogger.shared.logError("Error message to file", category: "test")

// Test security logging
SecurityLogger.shared.logUnsafeURL(url: "https://example.com/path?token=secret123", reason: "Testing file logging")

// Test with metadata
FMLogger.shared.logInfo("Test with metadata", category: "test", metadata: [
    "userId": "12345",
    "action": "test_file_logging",
    "url": "https://api.example.com/users?token=secret-token"
])

print("Logging completed. Checking file contents...")

// Read and display file contents
if FileManager.default.fileExists(atPath: logFile.path) {
    do {
        let contents = try String(contentsOf: logFile)
        print("\n=== File Contents ===")
        print(contents)
        print("=== End of File Contents ===")
        
        // Verify sanitization worked
        if contents.contains("***") {
            print("✅ Sanitization working correctly!")
        } else {
            print("⚠️  Sanitization may not be working")
        }
    } catch {
        print("Error reading file: \(error)")
    }
} else {
    print("File was not created!")
}

print("\n✅ Test completed!")