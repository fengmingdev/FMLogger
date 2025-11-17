import Foundation
import FMLogger

// Test FileWriter directly
let tempDir = FileManager.default.temporaryDirectory
let logFile = tempDir.appendingPathComponent("direct_test.log")

print("=== DIRECT FILEWRITER TEST ===")
print("Log file path: \(logFile.path)")

// Create a simple FileWriter instance directly
let fileWriter = FileWriter(fileURL: logFile)

print("FileWriter created")

// Test writing directly
let testMessage = "Direct test message"
print("About to write: \(testMessage)")

Task {
    do {
        try await fileWriter.write(testMessage, level: .info)
        print("✅ Write completed successfully")
        
        // Wait a bit
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Check if file exists
        if FileManager.default.fileExists(atPath: logFile.path) {
            print("✅ File was created!")
            do {
                let contents = try String(contentsOf: logFile)
                print("File contents: \(contents)")
            } catch {
                print("Error reading file: \(error)")
            }
        } else {
            print("❌ File was not created!")
        }
    } catch {
        print("❌ Write failed: \(error)")
    }
}

// Keep the program running long enough for the async operation
Thread.sleep(forTimeInterval: 2.0)
print("=== TEST COMPLETED ===")