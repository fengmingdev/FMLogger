//
//  Models.swift
//  FMLogger
//
//  Created by fengming on 2025/11/17.
//
//  日志模型与级别定义
//
import Foundation
#if os(iOS) || os(macOS) || os(tvOS) || os(watchOS)
import os.log
#endif

/// 日志级别枚举，定义了五种不同的日志严重程度
///
/// 日志级别用于控制日志的输出和过滤，从最低到最高依次为：
/// - debug: 调试信息，仅在开发环境中使用
/// - info: 一般信息，记录正常的应用行为
/// - warning: 警告信息，记录可能的问题但不影响功能
/// - error: 错误信息，记录影响功能的问题
/// - critical: 严重错误，记录可能导致崩溃的问题
///
/// 使用示例：
/// ```swift
/// FMLogger.shared.logDebug("调试信息", category: "network")
/// FMLogger.shared.logError("网络错误", category: "api", metadata: ["code": 404])
/// ```
///
/// - Note: 日志级别支持比较操作，可以方便地进行级别过滤
/// - SeeAlso: `LogEntry`, `LoggerConfiguration`
public enum LogLevel: String, CaseIterable, Comparable {
    /// 调试级别，用于详细的调试信息
    /// 仅在开发环境中启用，生产环境通常会被过滤掉
    case debug = "DEBUG"
    
    /// 信息级别，用于记录一般的应用状态和行为
    /// 最常用的日志级别，适用于正常的业务流程记录
    case info = "INFO"
    
    /// 警告级别，用于记录可能的问题或异常情况
    /// 不会导致应用崩溃，但需要关注的情况
    case warning = "WARNING"
    
    /// 错误级别，用于记录影响功能的问题
    /// 如网络请求失败、数据解析错误等
    case error = "ERROR"
    
    /// 严重级别，用于记录严重的系统错误
    /// 可能导致应用不稳定或崩溃的问题
    case critical = "CRITICAL"
    
    /// 日志级别的严重程度数值，用于比较和过滤
    ///
    /// 数值范围从 0 (debug) 到 4 (critical)，数值越大表示级别越严重
    public var severity: Int {
        switch self {
        case .debug: return 0
        case .info: return 1
        case .warning: return 2
        case .error: return 3
        case .critical: return 4
        }
    }
    
    /// 比较两个日志级别的严重程度
    ///
    /// 用于日志级别的排序和过滤操作
    /// - Parameters:
    ///   - lhs: 左侧日志级别
    ///   - rhs: 右侧日志级别
    /// - Returns: 如果左侧级别小于右侧级别返回 true
    public static func < (lhs: LogLevel, rhs: LogLevel) -> Bool {
        lhs.severity < rhs.severity
    }
    
    /// 将日志级别映射到对应的 OSLogType
    ///
    /// 用于集成系统日志框架，确保日志级别的一致性
    /// - Note: critical 级别映射到 OSLogType.error，因为 OSLog 没有 critical 类型
    public var osLogType: OSLogType {
        switch self {
        case .debug: return .debug
        case .info: return .info
        case .warning: return .default
        case .error: return .error
        case .critical: return .error
        }
    }
}

/// 日志条目结构体，封装了完整的日志信息
///
/// LogEntry 包含了日志的所有相关信息，包括时间戳、级别、消息内容、
/// 元数据以及调用上下文信息。该结构体是日志系统的核心数据载体。
///
/// 使用示例：
/// ```swift
/// let entry = LogEntry(
///     level: .info,
///     category: "network",
///     message: "API请求成功",
///     metadata: ["statusCode": 200, "duration": 0.5],
///     file: #file,
///     function: #function,
///     line: #line
/// )
/// ```
///
/// - Note: 所有属性都是只读的，一旦创建就不能修改
/// - SeeAlso: `LogLevel`, `FMLogger`
public struct LogEntry {
    /// 日志条目的唯一标识符
    public let id: UUID
    
    /// 日志创建时间戳
    public let timestamp: Date
    
    /// 日志级别
    public let level: LogLevel
    
    /// 日志分类，用于组织和筛选日志
    public let category: String
    
    /// 日志消息内容
    public let message: String
    
    /// 可选的元数据，包含额外的结构化信息
    public let metadata: [String: Any]?
    
    /// 调用日志的文件路径
    public let file: String
    
    /// 调用日志的函数名
    public let function: String
    
    /// 调用日志的行号
    public let line: Int
    
    /// 创建日志的线程信息
    public let thread: Thread
    
    /// 初始化一个新的日志条目
    ///
    /// - Parameters:
    ///   - id: 日志条目的唯一标识符，默认为自动生成
    ///   - timestamp: 日志创建时间，默认为当前时间
    ///   - level: 日志级别
    ///   - category: 日志分类
    ///   - message: 日志消息内容
    ///   - metadata: 可选的元数据
    ///   - file: 调用文件路径
    ///   - function: 调用函数名
    ///   - line: 调用行号
    ///   - thread: 创建线程，默认为当前线程
    public init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        level: LogLevel,
        category: String,
        message: String,
        metadata: [String: Any]? = nil,
        file: String,
        function: String,
        line: Int,
        thread: Thread = Thread.current
    ) {
        self.id = id
        self.timestamp = timestamp
        self.level = level
        self.category = category
        self.message = message
        self.metadata = metadata
        self.file = file
        self.function = function
        self.line = line
        self.thread = thread
    }
}