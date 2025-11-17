//
//  SecurityLogger.swift
//  FMLogger
//
//  Created by fengming on 2025/11/17.
//
//  安全事件专用日志记录器
//
import Foundation
import FMLogger

/// 安全日志记录器，专门用于记录安全相关的事件和威胁
///
/// SecurityLogger 提供了一个专门用于安全事件记录的接口，支持以下功能：
/// - 输入验证失败记录
/// - 不安全 URL 检测
/// - 数据大小限制监控
/// - 可疑活动检测
/// - 认证和授权失败记录
/// - 速率限制超限记录
/// - 各种安全威胁检测（CSRF、SQL注入、XSS）
/// - 暴力破解尝试检测
///
/// 使用示例：
/// ```swift
/// // 记录输入验证失败
/// SecurityLogger.shared.logInputValidationFailed(reason: "Invalid email format", input: userInput)
///
/// // 记录认证失败
/// SecurityLogger.shared.logAuthenticationFailure(reason: "Invalid credentials", username: username)
///
/// // 记录可疑活动
/// SecurityLogger.shared.logSuspiciousActivity(activity: "Multiple failed login attempts", details: ["count": 5])
/// ```
///
/// - Note: 所有安全相关的日志都会自动应用敏感数据清理规则
/// - SeeAlso: `FMLogger`, `FMLogFormatter`
public final class SecurityLogger {
    /// 共享实例，使用单例模式提供全局访问点
    public static let shared = SecurityLogger()
    
    /// 内部使用的 FMLogger 实例
    private let logger: FMLogger
    
    /// 私有初始化方法，确保单例模式
    private init() {
        self.logger = FMLogger.shared
    }
    
    /// 记录输入验证失败事件
    ///
    /// 当用户输入不符合预期格式或包含不安全内容时调用此方法
    ///
    /// - Parameters:
    ///   - reason: 验证失败的原因描述
    ///   - input: 可选的输入内容，会自动进行敏感数据清理
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logInputValidationFailed(
    ///     reason: "Invalid email format",
    ///     input: userInput
    /// )
    /// ```
    public func logInputValidationFailed(reason: String, input: String? = nil) {
        var metadata: [String: Any] = ["reason": reason]
        if let input = input {
            metadata["input"] = FMLogFormatter().sanitizeMetadata(["input": input])?["input"] ?? input
        }
        
        logger.logError("Input validation failed", category: "security", metadata: metadata)
    }
    
    /// 记录不安全的 URL 检测事件
    ///
    /// 当检测到潜在的恶意 URL 或不安全的链接时调用此方法
    ///
    /// - Parameters:
    ///   - url: 检测到的 URL，会自动进行敏感数据清理
    ///   - reason: 认为 URL 不安全的原因
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logUnsafeURL(
    ///     url: "http://suspicious-site.com/phishing",
    ///     reason: "Known phishing domain"
    /// )
    /// ```
    public func logUnsafeURL(url: String, reason: String) {
        let sanitizedURL = FMLogFormatter().sanitizeMetadata(["url": url])?["url"] ?? url
        let metadata: [String: Any] = [
            "url": sanitizedURL,
            "reason": reason
        ]
        
        logger.logWarning("Unsafe URL detected", category: "security", metadata: metadata)
    }
    
    /// 记录数据大小超限事件
    ///
    /// 当接收到的数据超过允许的最大大小时调用此方法，防止 DoS 攻击
    ///
    /// - Parameters:
    ///   - actualSize: 实际数据大小（字节）
    ///   - maxSize: 允许的最大大小（字节）
    ///
    /// 使用示例：
    /// ```swift
    /// if dataSize > maxAllowedSize {
    ///     SecurityLogger.shared.logDataTooLarge(
    ///         actualSize: dataSize,
    ///         maxSize: maxAllowedSize
    ///     )
    /// }
    /// ```
    public func logDataTooLarge(actualSize: Int, maxSize: Int) {
        let metadata: [String: Any] = [
            "actualSize": actualSize,
            "maxSize": maxSize,
            "exceededBy": actualSize - maxSize
        ]
        
        logger.logWarning("Data size limit exceeded", category: "security", metadata: metadata)
    }
    
    /// 记录可疑活动检测事件
    ///
    /// 当检测到异常或可疑的用户行为时调用此方法
    ///
    /// - Parameters:
    ///   - activity: 可疑活动的描述
    ///   - details: 可选的详细信息，会自动进行敏感数据清理
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logSuspiciousActivity(
    ///     activity: "Multiple failed login attempts",
    ///     details: ["count": 5, "timeWindow": "5 minutes"]
    /// )
    /// ```
    public func logSuspiciousActivity(activity: String, details: [String: Any]? = nil) {
        var metadata: [String: Any] = ["activity": activity]
        if let details = details {
            metadata["details"] = FMLogFormatter().sanitizeMetadata(details)
        }
        
        logger.logError("Suspicious activity detected", category: "security", metadata: metadata)
    }
    
    /// 记录认证失败事件
    ///
    /// 当用户认证失败时调用此方法，用于跟踪潜在的暴力破解尝试
    ///
    /// - Parameters:
    ///   - reason: 认证失败的原因
    ///   - username: 可选的用户名，用于跟踪特定账户的尝试
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logAuthenticationFailure(
    ///     reason: "Invalid password",
    ///     username: userInput
    /// )
    /// ```
    public func logAuthenticationFailure(reason: String, username: String? = nil) {
        var metadata: [String: Any] = ["reason": reason]
        if let username = username {
            metadata["username"] = username
        }
        
        logger.logWarning("Authentication failure", category: "security", metadata: metadata)
    }
    
    /// 记录授权失败事件
    ///
    /// 当已认证用户尝试访问未授权资源时调用此方法
    ///
    /// - Parameters:
    ///   - reason: 授权失败的原因
    ///   - userId: 可选的用户 ID
    ///   - resource: 可选的被访问资源
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logAuthorizationFailure(
    ///     reason: "Insufficient permissions",
    ///     userId: currentUser.id,
    ///     resource: "admin/settings"
    /// )
    /// ```
    public func logAuthorizationFailure(reason: String, userId: String? = nil, resource: String? = nil) {
        var metadata: [String: Any] = ["reason": reason]
        if let userId = userId {
            metadata["userId"] = userId
        }
        if let resource = resource {
            metadata["resource"] = resource
        }
        
        logger.logWarning("Authorization failure", category: "security", metadata: metadata)
    }
    
    /// 记录速率限制超限事件
    ///
    /// 当用户或客户端超过配置的速率限制时调用此方法
    ///
    /// - Parameters:
    ///   - endpoint: 被访问的端点
    ///   - limit: 速率限制数量
    ///   - window: 时间窗口（秒）
    ///   - identifier: 可选的客户端标识符
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logRateLimitExceeded(
    ///     endpoint: "/api/login",
    ///     limit: 5,
    ///     window: 60,
    ///     identifier: userIP
    /// )
    /// ```
    public func logRateLimitExceeded(endpoint: String, limit: Int, window: TimeInterval, identifier: String? = nil) {
        var metadata: [String: Any] = [
            "endpoint": endpoint,
            "limit": limit,
            "window": window
        ]
        if let identifier = identifier {
            metadata["identifier"] = identifier
        }
        
        logger.logWarning("Rate limit exceeded", category: "security", metadata: metadata)
    }
    
    /// 记录无效令牌检测事件
    ///
    /// 当检测到无效或过期的令牌时调用此方法
    ///
    /// - Parameters:
    ///   - token: 无效的令牌，会被部分掩码处理（显示前8位）
    ///   - reason: 令牌无效的原因
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logInvalidToken(
    ///     token: "abc123def456ghi789",
    ///     reason: "Token expired"
    /// )
    /// ```
    public func logInvalidToken(token: String, reason: String) {
        let sanitizedToken = String(token.prefix(8)) + String(repeating: "*", count: min(token.count - 8, 8))
        let metadata: [String: Any] = [
            "token": sanitizedToken,
            "reason": reason
        ]
        
        logger.logWarning("Invalid token detected", category: "security", metadata: metadata)
    }
    
    /// 记录 CSRF（跨站请求伪造）攻击尝试
    ///
    /// 当检测到潜在的 CSRF 攻击时调用此方法
    ///
    /// - Parameters:
    ///   - endpoint: 被攻击的端点
    ///   - token: 可选的 CSRF 令牌，会被部分掩码处理
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logCSRFAttempt(
    ///     endpoint: "/api/transfer",
    ///     token: invalidToken
    /// )
    /// ```
    public func logCSRFAttempt(endpoint: String, token: String? = nil) {
        var metadata: [String: Any] = ["endpoint": endpoint]
        if let token = token {
            metadata["token"] = String(token.prefix(8)) + String(repeating: "*", count: min(token.count - 8, 8))
        }
        
        logger.logError("CSRF attempt detected", category: "security", metadata: metadata)
    }
    
    /// 记录 SQL 注入攻击尝试
    ///
    /// 当检测到潜在的 SQL 注入攻击时调用此方法，这是最高级别的安全威胁
    ///
    /// - Parameters:
    ///   - input: 恶意输入，会自动进行敏感数据清理
    ///   - pattern: 检测到的 SQL 注入模式
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logSQLInjectionAttempt(
    ///     input: "'; DROP TABLE users; --",
    ///     pattern: "SQL comment and DROP statement"
    /// )
    /// ```
    public func logSQLInjectionAttempt(input: String, pattern: String) {
        let sanitizedInput = FMLogFormatter().sanitizeMetadata(["input": input])?["input"] ?? input
        let metadata: [String: Any] = [
            "input": sanitizedInput,
            "pattern": pattern
        ]
        
        logger.logCritical("SQL injection attempt detected", category: "security", metadata: metadata)
    }
    
    /// 记录 XSS（跨站脚本）攻击尝试
    ///
    /// 当检测到潜在的 XSS 攻击时调用此方法，这是最高级别的安全威胁
    ///
    /// - Parameters:
    ///   - input: 恶意输入，会自动进行敏感数据清理
    ///   - pattern: 检测到的 XSS 模式
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logXSSAttempt(
    ///     input: "<script>alert('xss')</script>",
    ///     pattern: "Script tag injection"
    /// )
    /// ```
    public func logXSSAttempt(input: String, pattern: String) {
        let sanitizedInput = FMLogFormatter().sanitizeMetadata(["input": input])?["input"] ?? input
        let metadata: [String: Any] = [
            "input": sanitizedInput,
            "pattern": pattern
        ]
        
        logger.logCritical("XSS attempt detected", category: "security", metadata: metadata)
    }
    
    /// 记录可疑文件上传尝试
    ///
    /// 当检测到潜在恶意的文件上传时调用此方法，用于检测文件类型欺骗等攻击
    ///
    /// - Parameters:
    ///   - filename: 上传的文件名
    ///   - size: 文件大小（字节）
    ///   - allowedTypes: 允许的文件类型列表
    ///   - actualType: 实际检测到的文件类型
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logFileUploadAttempt(
    ///     filename: "malicious.exe",
    ///     size: 1024,
    ///     allowedTypes: ["jpg", "png", "pdf"],
    ///     actualType: "exe"
    /// )
    /// ```
    public func logFileUploadAttempt(filename: String, size: Int, allowedTypes: [String], actualType: String) {
        let metadata: [String: Any] = [
            "filename": filename,
            "size": size,
            "allowedTypes": allowedTypes.joined(separator: ", "),
            "actualType": actualType
        ]
        
        logger.logWarning("Suspicious file upload attempt", category: "security", metadata: metadata)
    }
    
    /// 记录暴力破解尝试事件
    ///
    /// 当检测到暴力破解攻击时调用此方法，通常在短时间内多次失败尝试后触发
    ///
    /// - Parameters:
    ///   - identifier: 攻击目标标识符（如用户名、IP地址等）
    ///   - attempts: 尝试次数
    ///   - timeWindow: 时间窗口（秒）
    ///
    /// 使用示例：
    /// ```swift
    /// SecurityLogger.shared.logBruteForceAttempt(
    ///     identifier: "192.168.1.100",
    ///     attempts: 10,
    ///     timeWindow: 60
    /// )
    /// ```
    public func logBruteForceAttempt(identifier: String, attempts: Int, timeWindow: TimeInterval) {
        let metadata: [String: Any] = [
            "identifier": identifier,
            "attempts": attempts,
            "timeWindow": timeWindow
        ]
        
        logger.logError("Brute force attempt detected", category: "security", metadata: metadata)
    }
}