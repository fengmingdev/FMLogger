//
//  Configuration.swift
//  FMLogger
//
//  Created by fengming on 2025/11/17.
//
//  日志系统配置与输出目的地定义
//
import Foundation

/// 日志输出目标枚举，定义了日志可以输出的各种目的地
///
/// LogDestination 提供了灵活的日志输出配置，支持多种输出目标：
/// - 控制台输出：适用于开发和调试
/// - 文件输出：适用于生产环境日志持久化
/// - 系统日志：集成 OSLog 框架
/// - 自定义输出：支持用户自定义的日志写入器
///
/// 使用示例：
/// ```swift
/// let destinations: [LogDestination] = [
///     .console,
///     .file(URL(fileURLWithPath: "/var/log/app.log")),
///     .osLog(subsystem: "com.myapp", category: "network")
/// ]
/// ```
///
/// - Note: 可以同时配置多个输出目标
/// - SeeAlso: `LogWriter`, `LoggerConfiguration`
public enum LogDestination {
    /// 控制台输出，使用 print() 函数
    /// 适用于开发和调试环境
    case console
    
    /// 文件输出，指定日志文件的 URL
    /// 支持自动文件轮转和大小限制
    case file(URL)
    
    /// 系统日志输出，集成 OSLog 框架
    /// 适用于生产环境和系统级日志
    case osLog(subsystem: String, category: String)
    
    /// 自定义输出，使用用户自定义的 LogWriter 实现
    /// 提供最大的灵活性，支持任何自定义的日志处理逻辑
    case custom(LogWriter)
}

/// 日志配置结构体，定义了日志系统的所有配置选项
///
/// LoggerConfiguration 提供了全面的日志配置，包括输出目标、日志级别、
/// 性能设置、安全选项等。通过不同的配置组合，可以适应各种使用场景。
///
/// 使用示例：
/// ```swift
/// // 开发环境配置
/// let devConfig = LoggerConfiguration(
///     destinations: [.console],
///     minLevel: .debug,
///     enableSecurityLogging: true,
///     enablePerformanceLogging: true
/// )
///
/// // 生产环境配置
/// let prodConfig = LoggerConfiguration(
///     destinations: [.file(logURL), .osLog(subsystem: "com.myapp", category: "main")],
///     minLevel: .warning,
///     maxFileSize: 10 * 1024 * 1024, // 10MB
///     maxFileCount: 5
/// )
/// ```
///
/// - Note: 提供了预定义的配置：`.development`、`.production`、`.testing`
/// - SeeAlso: `LogDestination`, `LogLevel`, `FMLogger`
public struct LoggerConfiguration {
    /// 日志输出目标列表，可以同时输出到多个目标
    public let destinations: [LogDestination]
    
    /// 最小日志级别，低于此级别的日志将被忽略
    public let minLevel: LogLevel
    
    /// 是否启用安全日志记录
    /// 启用后会记录安全相关的事件，如认证失败、攻击尝试等
    public let enableSecurityLogging: Bool
    
    /// 是否启用性能日志记录
    /// 启用后会记录性能相关的指标，如内存使用、响应时间等
    public let enablePerformanceLogging: Bool
    
    /// 日志文件的最大大小（字节）
    /// 当文件达到此大小时会触发文件轮转
    public let maxFileSize: Int
    
    /// 日志文件的最大数量
    /// 用于控制日志文件的总数和磁盘空间使用
    public let maxFileCount: Int
    
    /// 是否在控制台输出中启用颜色
    /// 仅在支持颜色的终端中有效
    public let enableConsoleColors: Bool
    
    /// 是否启用异步日志模式
    /// 异步模式可以提高性能，但可能延迟日志输出
    public let asyncMode: Bool
    
    /// 内部队列的标签，用于标识和调试
    public let queueLabel: String
    
    /// 初始化日志配置
    ///
    /// - Parameters:
    ///   - destinations: 输出目标列表，默认为控制台
    ///   - minLevel: 最小日志级别，默认为 info
    ///   - enableSecurityLogging: 是否启用安全日志，默认为 true
    ///   - enablePerformanceLogging: 是否启用性能日志，默认为 false
    ///   - maxFileSize: 最大文件大小，默认为 10MB
    ///   - maxFileCount: 最大文件数量，默认为 5
    ///   - enableConsoleColors: 是否启用控制台颜色，默认为 true
    ///   - asyncMode: 是否启用异步模式，默认为 true
    ///   - queueLabel: 队列标签，默认为 "com.fmlogger.core"
    public init(
        destinations: [LogDestination] = [.console],
        minLevel: LogLevel = .info,
        enableSecurityLogging: Bool = true,
        enablePerformanceLogging: Bool = false,
        maxFileSize: Int = 10 * 1024 * 1024, // 10MB
        maxFileCount: Int = 5,
        enableConsoleColors: Bool = true,
        asyncMode: Bool = true,
        queueLabel: String = "com.fmlogger.core"
    ) {
        self.destinations = destinations
        self.minLevel = minLevel
        self.enableSecurityLogging = enableSecurityLogging
        self.enablePerformanceLogging = enablePerformanceLogging
        self.maxFileSize = maxFileSize
        self.maxFileCount = maxFileCount
        self.enableConsoleColors = enableConsoleColors
        self.asyncMode = asyncMode
        self.queueLabel = queueLabel
    }
}

public extension LoggerConfiguration {
    /// 开发环境配置
    ///
    /// 适用于开发阶段的配置，特点：
    /// - 输出到控制台
    /// - 最低级别为 debug，记录所有日志
    /// - 启用安全日志和性能日志
    /// - 启用控制台颜色输出
    ///
    /// 使用场景：Xcode 调试、开发测试、问题排查
    static let development = LoggerConfiguration(
        destinations: [.console],
        minLevel: .debug,
        enableSecurityLogging: true,
        enablePerformanceLogging: true,
        enableConsoleColors: true
    )
    
    /// 生产环境配置
    ///
    /// 适用于正式发布环境的配置，特点：
    /// - 输出到系统日志（OSLog）
    /// - 最低级别为 warning，只记录警告及以上级别
    /// - 启用安全日志，禁用性能日志
    /// - 禁用控制台颜色（生产环境不需要）
    ///
    /// 使用场景：App Store 版本、生产服务器、用户环境
    static let production = LoggerConfiguration(
        destinations: [.osLog(subsystem: "com.fmlogger", category: "main")],
        minLevel: .warning,
        enableSecurityLogging: true,
        enablePerformanceLogging: false,
        enableConsoleColors: false
    )
    
    /// 测试环境配置
    ///
    /// 适用于自动化测试的配置，特点：
    /// - 无输出目标，不记录任何日志
    /// - 最低级别为 critical，只记录严重错误
    /// - 禁用安全日志和性能日志
    ///
    /// 使用场景：单元测试、CI/CD 流水线、性能测试
    static let testing = LoggerConfiguration(
        destinations: [],
        minLevel: .critical,
        enableSecurityLogging: false,
        enablePerformanceLogging: false
    )
}