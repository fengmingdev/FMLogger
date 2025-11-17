//
//  Formatter.swift
//  FMLogger
//
//  Created by fengming on 2025/11/17.
//
//  日志格式化与敏感数据清理规则
//
import Foundation

/// 日志格式化器协议，定义了日志条目格式化的标准接口
///
/// LogFormatter 协议提供了日志格式化的基本功能，包括：
/// - 日志条目的文本格式化
/// - 元数据的清理和脱敏
///
/// 使用示例：
/// ```swift
/// struct CustomFormatter: LogFormatter {
///     func format(logEntry: LogEntry) -> String {
///         return "[\(logEntry.timestamp)] \(logEntry.message)"
///     }
///     
///     func sanitizeMetadata(_ metadata: [String: Any]?) -> [String: Any]? {
///         // 自定义清理逻辑
///         return metadata
///     }
/// }
/// ```
///
/// - Note: 实现应该确保线程安全
/// - SeeAlso: `FMLogFormatter`, `LogEntry`, `SanitizationRule`
public protocol LogFormatter {
    /// 格式化日志条目为字符串
    ///
    /// - Parameter logEntry: 要格式化的日志条目
    /// - Returns: 格式化后的日志字符串
    func format(logEntry: LogEntry) -> String
    
    /// 清理和脱敏元数据
    ///
    /// 移除或掩码敏感信息，如密码、token、API key 等
    /// - Parameter metadata: 原始元数据
    /// - Returns: 清理后的元数据，如果无需清理则返回原始数据
    func sanitizeMetadata(_ metadata: [String: Any]?) -> [String: Any]?
}

/// 默认日志格式化器，提供标准的日志格式化和安全清理功能
///
/// FMLogFormatter 提供了完整的日志格式化解决方案：
/// - 标准的时间戳和格式布局
/// - 自动敏感数据清理和脱敏
/// - 可配置的日期格式和清理规则
///
/// 使用示例：
/// ```swift
/// // 使用默认配置
/// let formatter = FMLogFormatter()
/// 
/// // 自定义配置
/// let customFormatter = FMLogFormatter(
///     dateFormat: "HH:mm:ss",
///     sanitizeRules: [URLSanitizationRule(), TokenSanitizationRule()]
/// )
/// ```
///
/// 默认格式：
/// `[2025-01-17 10:30:45.123] [INFO] [network] [APIClient.swift:42] 请求完成 - statusCode=200`
///
/// - Note: 格式化器是线程安全的，可以在多线程环境中共享使用
/// - SeeAlso: `SanitizationRule`, `DefaultSanitizationRules`
public struct FMLogFormatter: LogFormatter {
    /// 日期格式化器，用于格式化时间戳
    private let dateFormatter: DateFormatter
    
    /// 清理规则列表，用于敏感数据脱敏
    private let sanitizeRules: [SanitizationRule]
    
    /// 初始化日志格式化器
    ///
    /// - Parameters:
    ///   - dateFormat: 日期格式字符串，默认为 "yyyy-MM-dd HH:mm:ss.SSS"
    ///   - sanitizeRules: 清理规则列表，默认为所有默认规则
    public init(dateFormat: String = "yyyy-MM-dd HH:mm:ss.SSS", sanitizeRules: [SanitizationRule] = DefaultSanitizationRules.all) {
        self.dateFormatter = DateFormatter()
        self.dateFormatter.dateFormat = dateFormat
        self.sanitizeRules = sanitizeRules
    }
    
    /// 格式化日志条目为标准字符串格式
    ///
    /// 生成的格式：`[时间戳] [级别] [分类] [文件名:行号] 消息 - 元数据`
    ///
    /// - Parameter logEntry: 要格式化的日志条目
    /// - Returns: 格式化后的日志字符串
    public func format(logEntry: LogEntry) -> String {
        let timestamp = dateFormatter.string(from: logEntry.timestamp)
        let fileName = URL(fileURLWithPath: logEntry.file).lastPathComponent
        let metadataString = formatMetadata(logEntry.metadata)
        
        let baseFormat = "[\(timestamp)] [\(logEntry.level.rawValue)] [\(logEntry.category)] [\(fileName):\(logEntry.line)] \(logEntry.message)"
        
        if let metadataString = metadataString, !metadataString.isEmpty {
            return "\(baseFormat) - \(metadataString)"
        }
        
        return baseFormat
    }
    
    /// 清理和脱敏元数据
    ///
    /// 递归处理元数据中的所有字符串值，应用清理规则来移除或掩码敏感信息。
    /// 支持嵌套的字典结构。
    ///
    /// - Parameter metadata: 原始元数据
    /// - Returns: 清理后的元数据，如果原始数据为 nil 或无需清理则返回原始数据
    public func sanitizeMetadata(_ metadata: [String: Any]?) -> [String: Any]? {
        guard let metadata = metadata else { return nil }
        
        var sanitized = metadata
        
        for (key, value) in metadata {
            if let stringValue = value as? String {
                sanitized[key] = applySanitizationRules(to: stringValue)
            } else if let dictValue = value as? [String: Any] {
                sanitized[key] = sanitizeMetadata(dictValue)
            } else {
                sanitized[key] = value
            }
        }
        
        return sanitized
    }
    
    private func formatMetadata(_ metadata: [String: Any]?) -> String? {
        guard let metadata = metadata else { return nil }
        
        let sanitizedMetadata = sanitizeMetadata(metadata)
        
        return sanitizedMetadata?.map { key, value in
            "\(key)=\(formatValue(value))"
        }.joined(separator: ", ")
    }
    
    private func formatValue(_ value: Any) -> String {
        if let stringValue = value as? String {
            return "\"\(stringValue)\""
        } else if let numberValue = value as? NSNumber {
            return numberValue.stringValue
        } else if let boolValue = value as? Bool {
            return boolValue ? "true" : "false"
        } else {
            return String(describing: value)
        }
    }
    
    private func applySanitizationRules(to value: String) -> String {
        return sanitizeRules.reduce(value) { sanitized, rule in
            rule.apply(to: sanitized)
        }
    }
}

/// 数据清理规则协议，定义了敏感信息清理的标准接口
///
/// SanitizationRule 提供了统一的敏感数据清理机制，
/// 用于移除或掩码日志中的敏感信息，防止信息泄露。
///
/// 使用示例：
/// ```swift
/// struct CustomSanitizationRule: SanitizationRule {
///     func apply(to value: String) -> String {
///         // 自定义清理逻辑
///         return value.replacingOccurrences(of: "password=\\w+", with: "password=***")
///     }
/// }
/// ```
///
/// - Note: 实现应该确保线程安全，因为可能在多线程环境中使用
/// - SeeAlso: `URLSanitizationRule`, `TokenSanitizationRule`, `PasswordSanitizationRule`
public protocol SanitizationRule {
    /// 应用清理规则到字符串值
    ///
    /// - Parameter value: 原始字符串值
    /// - Returns: 清理后的字符串值
    func apply(to value: String) -> String
}

/// URL 清理规则，用于清理 URL 中的敏感信息
///
/// URLSanitizationRule 会自动识别和清理 URL 中的敏感信息：
/// - 移除或掩码 URL 中的密码部分
/// - 清理查询参数中的敏感字段（token、key、secret）
///
/// 使用示例：
/// ```swift
/// let rule = URLSanitizationRule()
/// let cleanURL = rule.apply(to: "https://user:pass@example.com/api?token=secret123&user=john")
/// // 结果: "https://user:***@example.com/api?token=***&user=john"
/// ```
///
/// - Note: 只处理有效的 URL，无效 URL 会原样返回
/// - SeeAlso: `TokenSanitizationRule`, `PasswordSanitizationRule`
public struct URLSanitizationRule: SanitizationRule {
    public init() {}
    
    /// 应用 URL 清理规则
    ///
    /// 清理 URL 中的密码和敏感查询参数
    /// - Parameter value: 包含 URL 的字符串
    /// - Returns: 清理后的 URL 字符串
    public func apply(to value: String) -> String {
        guard let url = URL(string: value) else { return value }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.password = "***"
        
        if let queryItems = components?.queryItems {
            let sanitizedQueryItems = queryItems.map { item -> URLQueryItem in
                if item.name.lowercased().contains("token") ||
                   item.name.lowercased().contains("key") ||
                   item.name.lowercased().contains("secret") {
                    return URLQueryItem(name: item.name, value: "***")
                }
                return item
            }
            components?.queryItems = sanitizedQueryItems
        }
        
        return components?.url?.absoluteString ?? value
    }
}

/// Token 清理规则，用于清理各种令牌和密钥
///
/// TokenSanitizationRule 会自动识别和清理以下类型的敏感信息：
/// - token: 通用令牌
/// - api_key: API 密钥
/// - bearer: Bearer 令牌
/// - authorization: 授权信息
///
/// 使用示例：
/// ```swift
/// let rule = TokenSanitizationRule()
/// let cleanText = rule.apply(to: "token=abc123def456 api_key=secret789")
/// // 结果: "token=******** api_key=********"
/// ```
///
/// - Note: 使用正则表达式匹配，支持不区分大小写
/// - SeeAlso: `URLSanitizationRule`, `PasswordSanitizationRule`
public struct TokenSanitizationRule: SanitizationRule {
    /// 令牌匹配模式列表
    private let tokenPatterns = [
        "(?i)token[\\s:=]+([A-Za-z0-9_\\-]+)",
        "(?i)api[_-]?key[\\s:=]+([A-Za-z0-9_\\-]+)",
        "(?i)bearer[\\s]+([A-Za-z0-9_\\-.]+)",
        "(?i)authorization[\\s:=]+([A-Za-z0-9_\\-\\s]+)"
    ]
    
    public init() {}
    
    /// 应用令牌清理规则
    ///
    /// 清理文本中的各种令牌和密钥，使用掩码保护敏感信息
    /// - Parameter value: 包含令牌的文本
    /// - Returns: 清理后的文本
    public func apply(to value: String) -> String {
        var sanitized = value
        
        for pattern in tokenPatterns {
            let regex = try? NSRegularExpression(pattern: pattern, options: [])
            let matches = regex?.matches(in: value, options: [], range: NSRange(location: 0, length: value.utf16.count))
            
            matches?.reversed().forEach { match in
                if match.numberOfRanges > 1 {
                    let range = match.range(at: 1)
                    if let swiftRange = Range(range, in: sanitized) {
                        let token = String(sanitized[swiftRange])
                        let maskedToken = String(repeating: "*", count: min(token.count, 8))
                        sanitized.replaceSubrange(swiftRange, with: maskedToken)
                    }
                }
            }
        }
        
        return sanitized
    }
}

/// 密码清理规则，用于清理密码相关的敏感信息
///
/// PasswordSanitizationRule 会自动识别和清理以下类型的密码信息：
/// - password: 密码字段
/// - pwd: 密码缩写
/// - pass: 密码相关字段
///
/// 使用示例：
/// ```swift
/// let rule = PasswordSanitizationRule()
/// let cleanText = rule.apply(to: "password=secret123 pwd=abc456")
/// // 结果: "password=*** pwd=***"
/// ```
///
/// - Note: 使用正则表达式匹配，支持不区分大小写
/// - SeeAlso: `URLSanitizationRule`, `TokenSanitizationRule`
public struct PasswordSanitizationRule: SanitizationRule {
    /// 密码匹配模式列表
    private let passwordPatterns = [
        "(?i)password[\\s:=]+([^\\s,]+)",
        "(?i)pwd[\\s:=]+([^\\s,]+)",
        "(?i)pass[\\s:=]+([^\\s,]+)"
    ]
    
    /// 初始化密码清理规则
    public init() {}
    
    /// 应用密码清理规则
    ///
    /// 清理文本中的密码信息，使用固定掩码保护敏感信息
    /// - Parameter value: 包含密码的文本
    /// - Returns: 清理后的文本
    public func apply(to value: String) -> String {
        var sanitized = value
        
        for pattern in passwordPatterns {
            let regex = try? NSRegularExpression(pattern: pattern, options: [])
            let matches = regex?.matches(in: value, options: [], range: NSRange(location: 0, length: value.utf16.count))
            
            matches?.reversed().forEach { match in
                if match.numberOfRanges > 1 {
                    let range = match.range(at: 1)
                    if let swiftRange = Range(range, in: sanitized) {
                        sanitized.replaceSubrange(swiftRange, with: "***")
                    }
                }
            }
        }
        
        return sanitized
    }
}

/// 默认清理规则集合，提供常用的敏感信息清理规则
///
/// DefaultSanitizationRules 提供了一组预定义的清理规则，涵盖了常见的敏感信息类型：
/// - URL 清理：清理 URL 中的密码和敏感查询参数
/// - Token 清理：清理各种令牌和密钥
/// - Password 清理：清理密码相关信息
///
/// 使用示例：
/// ```swift
/// // 使用所有默认规则
/// let formatter = FMLogFormatter(sanitizeRules: DefaultSanitizationRules.all)
///
/// // 使用部分规则
/// let customRules = [
///     DefaultSanitizationRules.all[0], // 只使用 URL 清理
///     DefaultSanitizationRules.all[1]  // 只使用 Token 清理
/// ]
/// let formatter = FMLogFormatter(sanitizeRules: customRules)
/// ```
///
/// - Note: 规则按照数组顺序依次应用，顺序可能影响最终清理结果
/// - SeeAlso: `SanitizationRule`, `FMLogFormatter`
public struct DefaultSanitizationRules {
    /// 所有默认清理规则的集合
    ///
    /// 包含 URL、Token 和 Password 清理规则，按照此顺序应用
    public static let all: [SanitizationRule] = [
        URLSanitizationRule(),
        TokenSanitizationRule(),
        PasswordSanitizationRule()
    ]
}