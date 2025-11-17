//
//  Logger.swift
//  FMLogger
//
//  Created by fengming on 2025/11/17.
//
//  核心日志记录器，提供统一日志接口与输出管理
//
import Foundation

/// FMLogger 是一个功能完整的日志记录框架，支持多平台、多目标输出和高级安全特性。
///
/// FMLogger 提供了统一的日志接口，支持以下特性：
/// - 五种日志级别：debug、info、warning、error、critical
/// - 多种输出目标：控制台、文件、OSLog、自定义写入器
/// - 自动敏感数据清理和脱敏
/// - 异步/同步日志模式
/// - 性能优化和内存管理
/// - 安全日志记录
///
/// 使用示例：
/// ```swift
/// // 基本日志记录
/// FMLogger.shared.logInfo("应用启动完成", category: "lifecycle")
///
/// // 带元数据的日志
/// FMLogger.shared.logError("网络请求失败", category: "network", metadata: [
///     "url": "https://api.example.com",
///     "statusCode": 404
/// ])
///
/// // 安全日志
/// SecurityLogger.shared.logAuthenticationFailure(reason: "无效凭证", username: "user123")
/// ```
///
/// - Note: FMLogger 使用单例模式，通过 `shared` 实例访问
/// - SeeAlso: `LoggerConfiguration`, `LogLevel`, `SecurityLogger`
public final class FMLogger {
    /// FMLogger 共享实例，使用单例模式确保全局一致性
    public static let shared = FMLogger()
    
    /// 内部并发队列，用于线程安全的配置管理
    private let queue = DispatchQueue(label: "com.fmlogger.core", attributes: .concurrent)
    
    /// 当前日志配置，使用线程安全访问
    private var _configuration: LoggerConfiguration
    
    /// 日志写入器集合，根据配置动态更新
    private var writers: [LogWriter] = []
    
    /// 日志格式化器，负责格式化日志条目
    private let formatter: LogFormatter
    
    /// 私有初始化方法，设置默认配置和格式化器
    ///
    /// 根据编译配置自动选择开发或生产环境：
    /// - Debug 构建：使用开发配置，启用详细日志记录
    /// - Release 构建：使用生产配置，仅记录警告及以上级别
    private init() {
        #if DEBUG
        self._configuration = .development
        #else
        self._configuration = .production
        #endif
        
        self.formatter = FMLogFormatter()
        setupWriters(with: _configuration)
    }
    
    /// 当前日志配置的线程安全访问
    ///
    /// 该属性提供对当前配置的只读访问，确保在多线程环境下的安全性
    public var configuration: LoggerConfiguration {
        queue.sync { _configuration }
    }
    
    /// 更新日志配置
    ///
    /// 该方法允许动态更新日志配置，包括输出目标、日志级别等设置。
    /// 更新操作是异步的，使用屏障确保线程安全。
    ///
    /// - Parameter configuration: 新的日志配置
    /// - Note: 配置更新会重新初始化所有日志写入器
    public func updateConfiguration(_ configuration: LoggerConfiguration) {
        queue.async(flags: .barrier) { [weak self] in
            self?._configuration = configuration
            self?.setupWriters(with: configuration)
        }
    }
    
    /// 记录日志的核心方法
    ///
    /// 该方法提供了最灵活的日志记录方式，支持所有日志参数。
    /// 日志级别会根据当前配置进行过滤，低于最小级别的日志将被忽略。
    ///
    /// - Parameters:
    ///   - message: 日志消息内容
    ///   - level: 日志级别，决定日志的重要性和输出目标
    ///   - category: 日志分类，用于组织和筛选日志
    ///   - metadata: 可选的元数据，包含额外的结构化信息
    ///   - file: 调用日志的文件名（自动填充）
    ///   - function: 调用日志的函数名（自动填充）
    ///   - line: 调用日志的行号（自动填充）
    ///
    /// - Note: 当日志级别低于配置的最小级别时，该日志将被忽略
    /// - SeeAlso: `logDebug`, `logInfo`, `logWarning`, `logError`, `logCritical`
    public func log(_ message: String,
                   level: LogLevel,
                   category: String,
                   metadata: [String: Any]? = nil,
                   file: String = #file,
                   function: String = #function,
                   line: Int = #line) {
        
        guard level >= configuration.minLevel else { return }
        
        let logEntry = LogEntry(
            level: level,
            category: category,
            message: message,
            metadata: metadata,
            file: file,
            function: function,
            line: line
        )
        
        if configuration.asyncMode {
            Task {
                await processLogEntry(logEntry)
            }
        } else {
            let semaphore = DispatchSemaphore(value: 0)
            Task {
                await processLogEntry(logEntry)
                semaphore.signal()
            }
            semaphore.wait()
        }
    }
    
    /// 记录调试级别日志
    ///
    /// 用于记录详细的调试信息，通常在开发环境中使用。
    /// 在生产环境中，调试日志通常会被过滤掉。
    ///
    /// - Parameters:
    ///   - message: 调试消息内容
    ///   - category: 日志分类
    ///   - metadata: 可选的元数据
    ///   - file: 调用文件（自动）
    ///   - function: 调用函数（自动）
    ///   - line: 调用行号（自动）
    public func logDebug(_ message: String,
                        category: String,
                        metadata: [String: Any]? = nil,
                        file: String = #file,
                        function: String = #function,
                        line: Int = #line) {
        log(message, level: .debug, category: category, metadata: metadata, file: file, function: function, line: line)
    }
    
    /// 记录信息级别日志
    ///
    /// 用于记录一般性的信息日志，如应用状态变化、用户操作等。
    /// 这是最常使用的日志级别。
    ///
    /// - Parameters:
    ///   - message: 信息消息内容
    ///   - category: 日志分类
    ///   - metadata: 可选的元数据
    ///   - file: 调用文件（自动）
    ///   - function: 调用函数（自动）
    ///   - line: 调用行号（自动）
    public func logInfo(_ message: String,
                       category: String,
                       metadata: [String: Any]? = nil,
                       file: String = #file,
                       function: String = #function,
                       line: Int = #line) {
        log(message, level: .info, category: category, metadata: metadata, file: file, function: function, line: line)
    }
    
    /// 记录警告级别日志
    ///
    /// 用于记录可能的问题或异常情况，但不会导致应用崩溃。
    /// 如网络延迟、缓存未命中、降级处理等。
    ///
    /// - Parameters:
    ///   - message: 警告消息内容
    ///   - category: 日志分类
    ///   - metadata: 可选的元数据
    ///   - file: 调用文件（自动）
    ///   - function: 调用函数（自动）
    ///   - line: 调用行号（自动）
    public func logWarning(_ message: String,
                          category: String,
                          metadata: [String: Any]? = nil,
                          file: String = #file,
                          function: String = #function,
                          line: Int = #line) {
        log(message, level: .warning, category: category, metadata: metadata, file: file, function: function, line: line)
    }
    
    /// 记录错误级别日志
    ///
    /// 用于记录错误情况，如网络请求失败、数据解析错误等。
    /// 这些错误通常会影响功能的正常使用。
    ///
    /// - Parameters:
    ///   - message: 错误消息内容
    ///   - category: 日志分类
    ///   - metadata: 可选的元数据
    ///   - file: 调用文件（自动）
    ///   - function: 调用函数（自动）
    ///   - line: 调用行号（自动）
    public func logError(_ message: String,
                        category: String,
                        metadata: [String: Any]? = nil,
                        file: String = #file,
                        function: String = #function,
                        line: Int = #line) {
        log(message, level: .error, category: category, metadata: metadata, file: file, function: function, line: line)
    }
    
    /// 记录严重级别日志
    ///
    /// 用于记录严重的系统错误，可能导致应用不稳定或崩溃。
    /// 这类日志需要立即关注和处理。
    ///
    /// - Parameters:
    ///   - message: 严重错误消息内容
    ///   - category: 日志分类
    ///   - metadata: 可选的元数据
    ///   - file: 调用文件（自动）
    ///   - function: 调用函数（自动）
    ///   - line: 调用行号（自动）
    public func logCritical(_ message: String,
                           category: String,
                           metadata: [String: Any]? = nil,
                           file: String = #file,
                           function: String = #function,
                           line: Int = #line) {
        log(message, level: .critical, category: category, metadata: metadata, file: file, function: function, line: line)
    }
    
    private func setupWriters(with configuration: LoggerConfiguration) {
        writers.removeAll()
        
        for destination in configuration.destinations {
            switch destination {
            case .console:
                writers.append(ConsoleWriter(enableColors: configuration.enableConsoleColors))
            case .file(let url):
                writers.append(FileWriter(fileURL: url, maxFileSize: configuration.maxFileSize, maxFileCount: configuration.maxFileCount))
            case .osLog(let subsystem, let category):
                writers.append(OSLogWriter(subsystem: subsystem, category: category))
            case .custom(let writer):
                writers.append(writer)
            }
        }
    }
    
    private func processLogEntry(_ logEntry: LogEntry) async {
        let formattedLog = formatter.format(logEntry: logEntry)
        
        await withTaskGroup(of: Void.self) { group in
            for writer in writers {
                group.addTask {
                    do {
                        try await writer.write(formattedLog, level: logEntry.level)
                    } catch {
                        // Log the error but don't crash
                        print("Failed to write log: \(error)")
                    }
                }
            }
        }
    }
    
    /// 刷新所有日志写入器，确保所有待写入的日志都被立即写入目标
    ///
    /// 此方法会并发地刷新所有配置的日志写入器，确保在应用退出或关键操作前
    /// 所有缓冲的日志数据都被正确写入。如果某个写入器刷新失败，会记录错误
    /// 但不会中断其他写入器的刷新过程。
    ///
    /// 使用示例：
    /// ```swift
    /// // 在应用退出前刷新日志
    /// Task {
    ///     await FMLogger.shared.flush()
    /// }
    ///
    /// // 在关键操作后确保日志写入
    /// Task {
    ///     FMLogger.shared.logCritical("关键操作完成", category: "operation")
    ///     await FMLogger.shared.flush()
    /// }
    /// ```
    ///
    /// - Note: 此方法使用并发任务组同时刷新所有写入器，性能高效
    /// - Important: 如果某个写入器刷新失败，错误会被记录但不会抛出异常
    public func flush() async {
        await withTaskGroup(of: Void.self) { group in
            for writer in writers {
                group.addTask {
                    do {
                        try await writer.flush()
                    } catch {
                        print("Failed to flush writer: \(error)")
                    }
                }
            }
        }
    }
}

// MARK: - Convenience Extensions

public extension FMLogger {
    /// 记录网络请求日志
    ///
    /// 用于记录发出的网络请求，自动清理敏感头部信息。
    ///
    /// - Parameters:
    ///   - url: 请求URL
    ///   - method: HTTP方法 (GET, POST, etc.)
    ///   - headers: 请求头部，敏感信息会被自动清理
    ///
    /// - Note: 授权头部等敏感信息会被自动脱敏处理
    func logNetworkRequest(_ url: String, method: String, headers: [String: String]? = nil) {
        var metadata: [String: Any] = ["url": url, "method": method]
        if let headers = headers {
            metadata["headers"] = formatter.sanitizeMetadata(headers)
        }
        logInfo("Network request started", category: "network", metadata: metadata)
    }
    
    /// 记录网络响应日志
    ///
    /// 用于记录网络请求的响应结果，包含状态码和响应时间。
    ///
    /// - Parameters:
    ///   - url: 请求URL
    ///   - statusCode: HTTP状态码
    ///   - responseTime: 响应时间（秒）
    /// - Note: 响应时间以秒为单位，精确到毫秒
    /// - SeeAlso: `logNetworkRequest` 
    func logNetworkResponse(_ url: String, statusCode: Int, responseTime: TimeInterval) {
        let metadata: [String: Any] = [
            "url": url,
            "statusCode": statusCode,
            "responseTime": responseTime
        ]
        logInfo("Network request completed", category: "network", metadata: metadata)
    }
    
    /// 记录内存使用情况
    ///
    /// 用于监控应用的内存使用情况，通常在调试模式下使用。
    ///
    /// - Parameter usage: 内存使用量（MB）
    func logMemoryUsage(_ usage: Double) {
        let metadata: [String: Any] = ["usage": usage]
        logDebug("Memory usage: \(usage)MB", category: "memory", metadata: metadata)
    }
    
    /// 记录缓存操作
    ///
    /// 用于记录缓存的读写操作，帮助分析缓存命中率和性能。
    ///
    /// - Parameters:
    ///   - operation: 操作类型（set, get, delete, clear）
    ///   - key: 缓存键
    ///   - size: 缓存数据大小（可选）
    func logCacheOperation(_ operation: String, key: String, size: Int? = nil) {
        var metadata: [String: Any] = ["operation": operation, "key": key]
        if let size = size {
            metadata["size"] = size
        }
        logDebug("Cache \(operation): \(key)", category: "cache", metadata: metadata)
    }
}