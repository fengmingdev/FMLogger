//
//  Writers.swift
//  FMLogger
//
//  Created by fengming on 2025/11/17.
//
//  日志写入器协议与内置写入器实现
//
import Foundation

/// 日志写入器协议，定义了日志输出的基本接口
///
/// LogWriter 协议提供了统一的日志写入接口，支持各种输出目标。
/// 通过实现此协议，可以创建自定义的日志写入器，如数据库、网络服务等。
///
/// 使用示例：
/// ```swift
/// struct CustomWriter: LogWriter {
///     func write(_ formattedLog: String, level: LogLevel) async throws {
///         // 自定义写入逻辑
///         try await sendToRemoteServer(formattedLog)
///     }
///     
///     func flush() async throws {
///         // 刷新缓冲区
///     }
/// }
/// ```
///
/// - Note: 所有写入操作都是异步的，确保不会阻塞主线程
/// - SeeAlso: `ConsoleWriter`, `FileWriter`, `OSLogWriter`
public protocol LogWriter {
    /// 写入格式化的日志消息
    ///
    /// - Parameters:
    ///   - formattedLog: 已格式化的日志字符串
    ///   - level: 日志级别
    /// - Throws: 写入失败时抛出错误
    func write(_ formattedLog: String, level: LogLevel) async throws
    
    /// 刷新写入缓冲区
    ///
    /// 确保所有待写入的日志都被实际写入到目标中
    /// - Throws: 刷新失败时抛出错误
    func flush() async throws
}

/// 控制台日志写入器，将日志输出到标准输出
///
/// ConsoleWriter 支持彩色输出，可以根据日志级别显示不同的颜色。
/// 适用于开发环境和调试场景。
///
/// 颜色映射：
/// - debug: 灰色
/// - info: 绿色
/// - warning: 黄色
/// - error: 红色
/// - critical: 紫色
///
/// 使用示例：
/// ```swift
/// let writer = ConsoleWriter(enableColors: true)
/// try await writer.write("[INFO] 应用启动", level: .info)
/// ```
///
/// - Note: 控制台输出不支持刷新操作
/// - SeeAlso: `FileWriter`, `OSLogWriter`
public struct ConsoleWriter: LogWriter {
    /// 是否启用彩色输出
    private let enableColors: Bool
    
    /// 初始化控制台写入器
    ///
    /// - Parameter enableColors: 是否启用彩色输出，默认为 true
    public init(enableColors: Bool = true) {
        self.enableColors = enableColors
    }
    
    /// 写入格式化的日志到控制台
    ///
    /// 根据配置决定是否添加颜色，彩色输出有助于快速识别日志级别
    ///
    /// - Parameters:
    ///   - formattedLog: 已格式化的日志字符串
    ///   - level: 日志级别，用于确定输出颜色
    /// - Throws: 如果写入过程中发生错误（当前实现不会抛出，但遵循协议声明）
    public func write(_ formattedLog: String, level: LogLevel) async throws {
        if enableColors {
            let coloredLog = colorize(formattedLog, level: level)
            print(coloredLog)
        } else {
            print(formattedLog)
        }
    }
    
    /// 刷新控制台输出
    ///
    /// 控制台输出不需要显式刷新，此方法为空实现
    public func flush() async throws {
        // Console output doesn't need explicit flushing
    }
    
    /// 为日志文本添加颜色
    ///
    /// 根据日志级别返回对应颜色的 ANSI 转义序列
    /// - Parameters:
    ///   - text: 原始文本
    ///   - level: 日志级别
    /// - Returns: 带颜色的文本
    private func colorize(_ text: String, level: LogLevel) -> String {
        switch level {
        case .debug:
            return "\u{001B}[90m\(text)\u{001B}[0m" // Gray
        case .info:
            return "\u{001B}[32m\(text)\u{001B}[0m" // Green
        case .warning:
            return "\u{001B}[33m\(text)\u{001B}[0m" // Yellow
        case .error:
            return "\u{001B}[31m\(text)\u{001B}[0m" // Red
        case .critical:
            return "\u{001B}[35m\(text)\u{001B}[0m" // Magenta
        }
    }
}

/// 文件写入器，将日志写入文件系统并支持文件轮转
///
/// FileWriter 提供了持久化的日志存储功能：
/// - 自动文件轮转，防止单个文件过大
/// - 支持最大文件大小和文件数量限制
/// - 线程安全的文件写入操作
/// - 异步写入，不阻塞主线程
///
/// 使用示例：
/// ```swift
/// let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
/// let logURL = documentsURL.appendingPathComponent("app.log")
/// let fileWriter = FileWriter(
///     fileURL: logURL,
///     maxFileSize: 10 * 1024 * 1024, // 10MB
///     maxFileCount: 5
/// )
///
/// Task {
///     try await fileWriter.write("[INFO] 应用启动完成", level: .info)
/// }
/// ```
///
/// - Note: 文件写入器会自动创建日志文件和备份文件，支持日志轮转
/// - Important: 确保应用有文件写入权限
/// - SeeAlso: `LogWriter`, `ConsoleWriter`, `OSLogWriter`
public struct FileWriter: LogWriter {
    /// 日志文件 URL
    private let fileURL: URL
    
    /// 最大文件大小（字节）
    private let maxFileSize: Int
    
    /// 最大文件数量
    private let maxFileCount: Int
    
    /// 文件操作队列，确保线程安全
    private let fileQueue = DispatchQueue(label: "com.fmlogger.file", attributes: .concurrent)
    
    /// 初始化文件写入器
    ///
    /// - Parameters:
    ///   - fileURL: 日志文件的 URL
    ///   - maxFileSize: 单个日志文件的最大大小（字节），默认 10MB
    ///   - maxFileCount: 日志文件的最大数量，默认 5 个
    public init(fileURL: URL, maxFileSize: Int = 10 * 1024 * 1024, maxFileCount: Int = 5) {
        self.fileURL = fileURL
        self.maxFileSize = maxFileSize
        self.maxFileCount = maxFileCount
    }
    
    /// 写入日志到文件
    ///
    /// 自动处理文件轮转，当日志文件超过最大大小时创建新文件
    ///
    /// - Parameters:
    ///   - formattedLog: 格式化的日志字符串
    ///   - level: 日志级别
    /// - Throws: 如果文件写入失败会抛出 `LoggerError.writerFailed`
    public func write(_ formattedLog: String, level: LogLevel) async throws {
        try await withCheckedThrowingContinuation { continuation in
            fileQueue.async(flags: .barrier) {
                do {
                    // 检查文件大小并执行轮转
                    if self.shouldRotateFile() {
                        self.rotateFile()
                    }
                    
                    // 写入日志
                    let logLine = formattedLog + "\n"
                    if let data = logLine.data(using: .utf8) {
                        let fileHandle = try FileHandle(forWritingTo: self.fileURL)
                        fileHandle.seekToEndOfFile()
                        fileHandle.write(data)
                        fileHandle.closeFile()
                    }
                    
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: LoggerError.writerFailed(error))
                }
            }
        }
    }
    
    /// 刷新文件写入器
    ///
    /// 文件写入器不需要显式刷新，因为每次写入都是立即保存到磁盘的
    public func flush() async throws {
        // 文件写入器不需要显式刷新
    }
    
    /// 检查是否需要轮转文件
    private func shouldRotateFile() -> Bool {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return false
        }
        
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: fileURL.path)
            if let fileSize = attributes[.size] as? Int {
                return fileSize >= maxFileSize
            }
        } catch {
            print("Failed to check file size: \(error)")
        }
        
        return false
    }
    
    /// 执行文件轮转
    private func rotateFile() {
        // 关闭当前文件
        let currentFileURL = fileURL
        let fileExtension = fileURL.pathExtension
        let baseName = fileURL.deletingPathExtension().lastPathComponent
        let directory = fileURL.deletingLastPathComponent()
        
        // 轮转现有文件
        for index in (1..<maxFileCount).reversed() {
            let sourceURL = directory.appendingPathComponent("\(baseName).\(index).\(fileExtension)")
            let targetURL = directory.appendingPathComponent("\(baseName).\(index + 1).\(fileExtension)")
            
            if FileManager.default.fileExists(atPath: sourceURL.path) {
                do {
                    if FileManager.default.fileExists(atPath: targetURL.path) {
                        try FileManager.default.removeItem(at: targetURL)
                    }
                    try FileManager.default.moveItem(at: sourceURL, to: targetURL)
                } catch {
                    print("Failed to rotate file \(index): \(error)")
                }
            }
        }
        
        // 移动当前文件到 .1
        let firstBackupURL = directory.appendingPathComponent("\(baseName).1.\(fileExtension)")
        do {
            if FileManager.default.fileExists(atPath: firstBackupURL.path) {
                try FileManager.default.removeItem(at: firstBackupURL)
            }
            if FileManager.default.fileExists(atPath: currentFileURL.path) {
                try FileManager.default.moveItem(at: currentFileURL, to: firstBackupURL)
            }
        } catch {
            print("Failed to create first backup: \(error)")
        }
    }
}


import os.log

/// 系统日志写入器，集成 OSLog 框架
///
/// OSLogWriter 使用 Apple 的系统日志框架，提供高性能的日志记录。
/// 适用于生产环境和系统级日志记录。
///
/// 使用示例：
/// ```swift
/// let writer = OSLogWriter(subsystem: "com.myapp", category: "network")
/// try await writer.write("网络请求完成", level: .info)
/// ```
///
/// - Note: OSLog 是系统级日志，具有极高的性能和可靠性
/// - SeeAlso: `ConsoleWriter`, `FileWriter`, `os_log`
public struct OSLogWriter: LogWriter {
    /// 子系统标识符，通常使用应用的 bundle identifier
    private let subsystem: String
    
    /// 日志分类，用于组织和筛选日志
    private let category: String
    
    /// OSLog 实例，用于实际的日志写入
    private let osLog: OSLog
    
    /// 初始化系统日志写入器
    ///
    /// - Parameters:
    ///   - subsystem: 子系统标识符，如应用的 bundle identifier
    ///   - category: 日志分类，用于组织和筛选日志
    public init(subsystem: String, category: String) {
        self.subsystem = subsystem
        self.category = category
        self.osLog = OSLog(subsystem: subsystem, category: category)
    }
    
    /// 写入格式化的日志到系统日志
    ///
    /// 使用 os_log 函数将日志写入系统日志，自动映射日志级别
    ///
    /// - Parameters:
    ///   - formattedLog: 格式化的日志字符串
    ///   - level: 日志级别，会自动映射到 OSLogType
    public func write(_ formattedLog: String, level: LogLevel) async throws {
        os_log("%@", log: osLog, type: level.osLogType, formattedLog)
    }
    
    /// 刷新系统日志缓冲区
    ///
    /// OSLog 会自动管理缓冲区，不需要显式刷新
    public func flush() async throws {
        // OSLog doesn't need explicit flushing
    }
}

/// 日志系统错误枚举
///
/// LoggerError 定义了日志系统可能遇到的各种错误情况，
/// 帮助开发者诊断和处理日志相关的问题。
///
/// 错误类型：
/// - invalidConfiguration: 配置无效或不一致
/// - writerFailed: 日志写入失败
/// - formattingFailed: 日志格式化失败
/// - fileSystemError: 文件系统操作失败
/// - securityViolation: 安全违规操作
///
/// - Note: 所有错误都包含详细的错误信息，便于调试
/// - SeeAlso: `LogWriter`, `LogFormatter`
public enum LoggerError: Error {
    /// 配置无效或不一致
    case invalidConfiguration
    
    /// 日志写入失败，包含底层错误信息
    case writerFailed(Error)
    
    /// 日志格式化失败，包含底层错误信息
    case formattingFailed(Error)
    
    /// 文件系统操作失败，包含底层错误信息
    case fileSystemError(Error)
    
    /// 安全违规操作，如尝试记录敏感信息
    case securityViolation
}