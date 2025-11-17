# FMLogger

一个强大、灵活且安全的 Swift 日志系统框架，专为 Apple 平台设计。

## 特性

🎯 **统一日志级别**: 标准化的日志级别系统，支持 DEBUG、INFO、WARNING、ERROR、CRITICAL

🔒 **安全日志**: 内置敏感信息脱敏功能，自动处理 URL、Token、密码等敏感数据

📱 **多平台支持**: 支持 iOS、macOS、tvOS、watchOS

🎨 **多种输出目标**: 支持控制台、系统日志(OSLog)、文件、网络等多种输出方式

⚙️ **灵活配置**: 开发、生产、测试环境预设配置，支持自定义配置

🔧 **易于集成**: Swift Package Manager 支持，一行代码集成

📊 **性能监控**: 内置性能监控和统计功能

🚀 **异步写入**: 所有日志操作都是异步的，不会阻塞主线程

🛡️ **线程安全**: 完全线程安全的实现，可在多线程环境中安全使用

## 快速开始

### 1. 添加依赖

在 `Package.swift` 中添加：

```swift
dependencies: [
    .package(url: "https://github.com/fengmingdev/FMLogger.git", from: "1.0.0")
]
```

或者在 Xcode 中添加：
1. 打开 Xcode 项目
2. 选择 `File` → `Add Package Dependencies`
3. 输入 URL: `https://github.com/fengmingdev/FMLogger.git`
4. 点击 `Add Package`

### 2. 基础使用

```swift
import FMLogger

// 使用默认配置（自动根据 DEBUG/RELEASE 选择）
FMLogger.shared.log("应用启动", level: .info, category: "lifecycle")

// 使用便捷方法
FMLogger.shared.logDebug("调试信息", category: "network")
FMLogger.shared.logInfo("一般信息", category: "ui")
FMLogger.shared.logWarning("警告信息", category: "memory")
FMLogger.shared.logError("错误信息", category: "critical")
FMLogger.shared.logCritical("严重错误", category: "security")
```

### 3. 环境配置

```swift
// 开发环境配置（详细日志，输出到控制台）
FMLogger.shared.updateConfiguration(.development)

// 生产环境配置（只记录警告及以上，输出到系统日志）
FMLogger.shared.updateConfiguration(.production)

// 测试环境配置（禁用日志）
FMLogger.shared.updateConfiguration(.testing)
```

### 4. 安全日志

```swift
import FMLoggerSecurity

// 记录安全事件（自动脱敏敏感信息）
SecurityLogger.shared.logInputValidationFailed(reason: "URL格式无效")
SecurityLogger.shared.logUnsafeURL(url: "https://malicious-site.com/attack.jpg", reason: "黑名单域名")
SecurityLogger.shared.logDataTooLarge(actualSize: 10_000_000, maxSize: 5_000_000)
SecurityLogger.shared.logAuthenticationFailure(reason: "密码错误", username: "user123")
SecurityLogger.shared.logSuspiciousActivity(activity: "多次登录失败", details: ["count": 5])
```

## 高级用法

### 自定义配置

```swift
let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
let logURL = documentsURL.appendingPathComponent("app.log")

let customConfig = LoggerConfiguration(
    destinations: [
        .console,
        .file(logURL),
        .osLog(subsystem: "com.myapp", category: "main")
    ],
    minLevel: .info,
    enableSecurityLogging: true,
    enablePerformanceLogging: true,
    maxFileSize: 10 * 1024 * 1024, // 10MB
    maxFileCount: 5,
    enableConsoleColors: true
)
FMLogger.shared.updateConfiguration(customConfig)
```

### 自定义日志写入器

```swift
struct NetworkLogWriter: LogWriter {
    func write(_ formattedLog: String, level: LogLevel) async throws {
        // 发送到远程日志服务器
        try await sendToRemoteServer(formattedLog)
    }
    
    func flush() async throws {
        // 刷新网络缓冲区
    }
}

// 使用自定义写入器
let networkWriter = NetworkLogWriter()
FMLogger.shared.updateConfiguration(LoggerConfiguration(
    destinations: [.custom(networkWriter)],
    minLevel: .info
))
```

### 日志格式化

```swift
// 使用默认格式化器
let formatter = FMLogFormatter()
let entry = LogEntry(
    message: "测试消息",
    level: .info,
    category: "test",
    timestamp: Date(),
    metadata: ["key": "value"],
    file: "Test.swift",
    function: "testFunction",
    line: 42
)
let formatted = formatter.format(logEntry: entry)

// 自定义格式化器
struct CustomFormatter: LogFormatter {
    func format(logEntry: LogEntry) -> String {
        return "[\(logEntry.timestamp)] \([logEntry.level.rawValue]) \(logEntry.message)"
    }
    
    func sanitizeMetadata(_ metadata: [String: Any]?) -> [String: Any]? {
        return metadata // 自定义清理逻辑
    }
}
```

### 数据脱敏

```swift
let sensitiveData = [
    "url": "https://example.com/secret/path?token=abc123",
    "token": "secret-api-token-12345",
    "password": "user-password",
    "api_key": "sk-1234567890"
]

// 自动脱敏
let sanitized = FMLogFormatter.sanitizeMetadata(sensitiveData)
// 结果: URL中的token、api_key、password等敏感信息会被掩码处理

// 自定义脱敏规则
struct CustomSanitizationRule: SanitizationRule {
    func apply(to value: String) -> String {
        // 自定义脱敏逻辑
        return value.replacingOccurrences(of: "secret", with: "***")
    }
}

let customFormatter = FMLogFormatter(
    sanitizeRules: [
        URLSanitizationRule(),
        TokenSanitizationRule(),
        CustomSanitizationRule()
    ]
)
```

## 架构设计

### 核心组件

- **FMLogger**: 主日志管理器，负责配置和日志分发
- **FMLogFormatter**: 日志格式化和脱敏处理器
- **SecurityLogger**: 安全事件专用日志器
- **LogDestination**: 日志输出目标管理
- **LogWriter**: 日志写入器协议，支持自定义输出目标

### 日志级别映射

| LogLevel | OSLogType | SecuritySeverity | 控制台颜色 | 使用场景 |
|----------|-----------|------------------|------------|----------|
| DEBUG | debug | low | 灰色 | 开发调试信息 |
| INFO | info | low | 绿色 | 一般信息记录 |
| WARNING | default | medium | 黄色 | 警告信息 |
| ERROR | error | high | 红色 | 错误信息 |
| CRITICAL | error | critical | 紫色 | 严重错误 |

### 工作流程

1. **日志创建**: 应用调用 FMLogger 的日志方法
2. **日志格式化**: FMLogFormatter 处理日志格式和敏感信息脱敏
3. **日志分发**: 根据配置将日志分发到不同的 LogWriter
4. **日志输出**: 各个 LogWriter 将日志写入对应的目标（控制台、文件、系统日志等）

### 性能特性

- **异步写入**: 所有日志操作都是异步的，不会阻塞主线程
- **批量处理**: 支持批量日志写入，减少 I/O 操作
- **内存优化**: 智能内存管理，避免日志系统占用过多内存
- **线程安全**: 完全线程安全的实现，可在多线程环境中安全使用

## 最佳实践

### 1. 日志分类

使用清晰的分类名称：
```swift
// ✅ 推荐 - 具体明确的分类
FMLogger.shared.log("网络请求开始", level: .info, category: "network")
FMLogger.shared.log("缓存清理完成", level: .debug, category: "cache")
FMLogger.shared.log("用户登录成功", level: .info, category: "auth")
FMLogger.shared.log("数据库连接失败", level: .error, category: "database")

// ❌ 避免 - 过于笼统的分类
FMLogger.shared.log("开始", level: .info, category: "general")
FMLogger.shared.log("错误", level: .error, category: "error")
```

### 2. 敏感信息处理

```swift
// ✅ 自动脱敏 - 推荐方式
SecurityLogger.shared.logUnsafeURL(url: userInputURL, reason: "验证失败")
SecurityLogger.shared.logAuthenticationFailure(reason: "密码错误", username: userInput)

// ✅ 手动脱敏 - 需要时使用
let safeMetadata = FMLogFormatter.sanitizeMetadata([
    "userId": userId,
    "token": apiToken,
    "email": userEmail
])
FMLogger.shared.log("用户操作", level: .info, metadata: safeMetadata)

// ❌ 避免 - 直接记录敏感信息
FMLogger.shared.log("用户登录: \(username), 密码: \(password)", level: .info)
```

### 3. 性能考虑

```swift
// ✅ 推荐 - 使用编译时条件控制
#if DEBUG
FMLogger.shared.logDebug("详细调试信息", category: "performance")
FMLogger.shared.logDebug("内存使用: \(getMemoryUsage())", category: "memory")
#endif

// ✅ 推荐 - 异步日志记录
Task {
    await FMLogger.shared.logInfo("异步日志记录", category: "async")
}

// ❌ 避免 - 在生产环境记录过多调试信息
FMLogger.shared.logDebug("循环内部调试: \(i)", category: "loop")
```

### 4. 错误处理

```swift
// ✅ 推荐 - 记录详细的错误信息
do {
    try performRiskyOperation()
} catch let error as NetworkError {
    FMLogger.shared.logError("网络请求失败", category: "network", metadata: [
        "errorType": "NetworkError",
        "errorCode": error.code,
        "url": error.url
    ])
} catch {
    FMLogger.shared.logError("未知错误", category: "general", metadata: [
        "error": String(describing: error)
    ])
}

// ❌ 避免 - 只记录错误消息
FMLogger.shared.logError("出错了", category: "error")
```

### 5. 上下文信息

```swift
// ✅ 推荐 - 提供丰富的上下文信息
FMLogger.shared.logInfo("用户购买商品", category: "purchase", metadata: [
    "userId": userId,
    "productId": product.id,
    "price": product.price,
    "currency": product.currency,
    "timestamp": Date().timeIntervalSince1970
])

// ❌ 避免 - 信息过于简单
FMLogger.shared.logInfo("购买完成", category: "purchase")
```

## 性能优化

### 1. 异步日志

FMLogger 所有日志操作都是异步的，不会阻塞主线程：

```swift
// ✅ 异步日志记录
Task {
    await FMLogger.shared.logInfo("异步日志", category: "performance")
}

// ✅ 批量日志记录
Task {
    await withTaskGroup(of: Void.self) { group in
        for i in 0..<100 {
            group.addTask {
                await FMLogger.shared.logDebug("批量日志 \(i)", category: "batch")
            }
        }
    }
}
```

### 2. 内存管理

```swift
// ✅ 推荐 - 使用弱引用避免循环引用
class MyService {
    private let logger = FMLogger.shared
    
    deinit {
        logger.logInfo("Service 被释放", category: "memory")
    }
}

// ✅ 推荐 - 及时清理不需要的日志文件
FMLogger.shared.updateConfiguration(LoggerConfiguration(
    maxFileSize: 10 * 1024 * 1024,  // 10MB
    maxFileCount: 5  // 最多保留5个日志文件
))
```

### 3. 日志级别控制

```swift
// 生产环境只记录重要日志
#if DEBUG
    FMLogger.shared.updateConfiguration(.development)
#else
    FMLogger.shared.updateConfiguration(.production)
#endif

// 运行时动态调整日志级别
FMLogger.shared.updateConfiguration(LoggerConfiguration(
    minLevel: isDebugMode ? .debug : .warning
))
```

## API 参考

### FMLogger 主要方法

```swift
// 基础日志方法
func log(_ message: String, level: LogLevel, category: String, metadata: [String: Any]?, file: String, function: String, line: Int)

// 便捷方法
func logDebug(_ message: String, category: String, metadata: [String: Any]?, file: String, function: String, line: Int)
func logInfo(_ message: String, category: String, metadata: [String: Any]?, file: String, function: String, line: Int)
func logWarning(_ message: String, category: String, metadata: [String: Any]?, file: String, function: String, line: Int)
func logError(_ message: String, category: String, metadata: [String: Any]?, file: String, function: String, line: Int)
func logCritical(_ message: String, category: String, metadata: [String: Any]?, file: String, function: String, line: Int)

// 配置管理
func updateConfiguration(_ configuration: LoggerConfiguration)
func flush() async
```

### SecurityLogger 安全日志方法

```swift
// 输入验证
func logInputValidationFailed(reason: String, input: String?)

// URL 安全
func logUnsafeURL(url: String, reason: String)

// 数据大小限制
func logDataTooLarge(actualSize: Int, maxSize: Int)

// 认证授权
func logAuthenticationFailure(reason: String, username: String?)
func logAuthorizationFailure(reason: String, userId: String?, resource: String?)

// 安全威胁
func logSQLInjectionAttempt(input: String, pattern: String)
func logXSSAttempt(input: String, pattern: String)
func logCSRFAttempt(endpoint: String, token: String?)

// 其他安全事件
func logSuspiciousActivity(activity: String, details: [String: Any]?)
func logRateLimitExceeded(endpoint: String, limit: Int, window: TimeInterval, identifier: String?)
func logInvalidToken(token: String, reason: String)
func logBruteForceAttempt(identifier: String, attempts: Int, timeWindow: TimeInterval)
```

## 演示项目

运行演示项目查看所有功能：

```bash
cd FMLogger
swift run FMLoggerDemo
```

查看文件日志示例：
```bash
cd FMLogger
swift run FileTest
```

## 集成指南

### Swift Package Manager（推荐）

在 `Package.swift` 中添加：
```swift
dependencies: [
    .package(url: "https://github.com/fengmingdev/FMLogger.git", from: "1.0.0")
]
```

在目标依赖中添加：
```swift
.target(
    name: "YourApp",
    dependencies: [
        .product(name: "FMLogger", package: "FMLogger"),
        .product(name: "FMLoggerSecurity", package: "FMLogger") // 如果需要安全日志
    ]
)
```

#### 通过 Xcode 添加
1. 打开 Xcode 项目
2. 选择 `File` → `Add Package Dependencies`
3. 输入 URL: `https://github.com/fengmingdev/FMLogger.git`
4. 选择版本并点击 `Add Package`
5. 在目标设置中添加需要的库（FMLogger 和/或 FMLoggerSecurity）

### CocoaPods

在 `Podfile` 中添加：
```ruby
pod 'FMLogger', '~> 1.0.0'
```

然后运行：
```bash
pod install
```

### Carthage

在 `Cartfile` 中添加：
```
github "fengmingdev/FMLogger" ~> 1.0.0
```

然后运行：
```bash
carthage update
```

## 故障排除

### 常见问题

#### 1. 日志不显示

**问题**: 日志没有出现在控制台或文件中

**解决方案**:
```swift
// 检查日志级别
print("当前日志级别: \(FMLogger.shared.configuration.minLevel)")

// 确保使用正确的配置
FMLogger.shared.updateConfiguration(.development)

// 检查输出目标
print("日志目标: \(FMLogger.shared.configuration.destinations)")
```

#### 2. 文件日志写入失败

**问题**: 文件日志无法写入

**解决方案**:
```swift
// 检查文件权限
let fileURL = URL(fileURLWithPath: "/path/to/logfile.log")
let isWritable = FileManager.default.isWritableFile(atPath: fileURL.path)
print("文件可写: \(isWritable)")

// 使用应用沙盒内的路径
documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
let logURL = documentDirectory.appendingPathComponent("app.log")
```

#### 3. 内存使用过高

**问题**: 日志系统占用过多内存

**解决方案**:
```swift
// 限制日志文件大小和数量
FMLogger.shared.updateConfiguration(LoggerConfiguration(
    maxFileSize: 5 * 1024 * 1024,  // 5MB
    maxFileCount: 3  // 最多3个文件
))

// 定期清理旧日志文件
FMLogger.shared.flush()
```

#### 4. 安全日志误报

**问题**: 安全日志记录正常请求

**解决方案**:
```swift
// 调整安全日志敏感度
SecurityLogger.shared.logSuspiciousActivity(
    activity: "用户行为",
    details: ["confidence": 0.8]  // 设置置信度阈值
)
```

### 性能调优

#### 1. 生产环境配置

```swift
// 生产环境推荐配置
let productionConfig = LoggerConfiguration(
    destinations: [.osLog(subsystem: "com.myapp", category: "main")],
    minLevel: .warning,  // 只记录警告及以上级别
    enableConsoleColors: false,
    maxFileSize: 10 * 1024 * 1024,  // 10MB
    maxFileCount: 3
)
FMLogger.shared.updateConfiguration(productionConfig)
```

#### 2. 开发环境配置

```swift
// 开发环境推荐配置
let developmentConfig = LoggerConfiguration(
    destinations: [.console, .file(logURL)],
    minLevel: .debug,  // 记录所有级别
    enableConsoleColors: true,
    enableSecurityLogging: true,
    enablePerformanceLogging: true
)
FMLogger.shared.updateConfiguration(developmentConfig)
```

## 版本历史

### 1.0.0 (当前版本)
- ✨ 全新日志框架
- 🔒 内置安全日志功能
- 📱 多平台支持
- 🚀 异步日志写入
- 🛡️ 线程安全实现

## 贡献

欢迎提交 Issue 和 Pull Request！

### 贡献指南

1. Fork 项目
2. 创建特性分支 (`git checkout -b feature/amazing-feature`)
3. 提交更改 (`git commit -m 'Add some amazing feature'`)
4. 推送到分支 (`git push origin feature/amazing-feature`)
5. 创建 Pull Request

### 开发环境设置

```bash
git clone https://github.com/fengmingdev/FMLogger.git
cd FMLogger
swift build
swift test
```

## 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

## 作者

**fengming** - [GitHub Profile](https://github.com/fengmingdev)

## 致谢

- 感谢 Apple 提供的优秀日志框架和工具
- 感谢开源社区的贡献和反馈
- 特别感谢所有贡献者的支持