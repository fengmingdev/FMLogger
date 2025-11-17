import Foundation
import FMLogger
import FMLoggerSecurity

@main
struct FMLoggerDemo {
    static func main() {
        print("🚀 FMLogger Demo Application")
        print("============================")
        
        // 基本日志演示
        basicLoggingDemo()
        
        // 环境配置演示
        configurationDemo()
        
        // 安全日志演示
        securityLoggingDemo()
        
        // 性能监控演示
        performanceMonitoringDemo()
        
        // 网络日志演示
        networkLoggingDemo()
        
        // 文件日志演示
        fileLoggingDemo()
        
        print("\n✅ Demo completed successfully!")
    }
    
    static func basicLoggingDemo() {
        print("\n📋 Basic Logging Demo")
        print("---------------------")
        
        FMLogger.shared.logDebug("This is a debug message", category: "demo")
        FMLogger.shared.logInfo("Application started successfully", category: "lifecycle")
        FMLogger.shared.logWarning("Low memory warning", category: "memory")
        FMLogger.shared.logError("Failed to load configuration", category: "config")
        FMLogger.shared.logCritical("Application crashed", category: "critical")
        
        // 使用元数据
        FMLogger.shared.logInfo("User logged in", category: "user", metadata: [
            "userId": "12345",
            "username": "john_doe",
            "loginTime": Date().timeIntervalSince1970
        ])
    }
    
    static func configurationDemo() {
        print("\n⚙️ Configuration Demo")
        print("---------------------")
        
        // 开发环境配置
        print("Setting development configuration...")
        FMLogger.shared.updateConfiguration(.development)
        FMLogger.shared.logInfo("Development mode enabled", category: "config")
        FMLogger.shared.logDebug("Debug message in development", category: "debug")
        
        // 生产环境配置
        print("Setting production configuration...")
        FMLogger.shared.updateConfiguration(.production)
        FMLogger.shared.logInfo("Production mode enabled", category: "config")
        FMLogger.shared.logDebug("This debug message won't show in production", category: "debug")
        FMLogger.shared.logWarning("This warning will show in production", category: "warning")
        
        // 自定义配置
        print("Setting custom configuration...")
        let customConfig = LoggerConfiguration(
            destinations: [.console],
            minLevel: .info,
            enableSecurityLogging: true,
            enablePerformanceLogging: true,
            enableConsoleColors: true
        )
        FMLogger.shared.updateConfiguration(customConfig)
        FMLogger.shared.logInfo("Custom configuration applied", category: "config")
    }
    
    static func securityLoggingDemo() {
        print("\n🔒 Security Logging Demo")
        print("------------------------")
        
        // 输入验证失败
        SecurityLogger.shared.logInputValidationFailed(
            reason: "Invalid email format",
            input: "invalid-email-format"
        )
        
        // 不安全的 URL
        SecurityLogger.shared.logUnsafeURL(
            url: "https://malicious-site.com/attack.php?token=secret123",
            reason: "Blacklisted domain"
        )
        
        // 数据过大
        SecurityLogger.shared.logDataTooLarge(
            actualSize: 15_000_000,
            maxSize: 5_000_000
        )
        
        // 可疑活动
        SecurityLogger.shared.logSuspiciousActivity(
            activity: "Multiple failed login attempts",
            details: ["attempts": 5, "timeWindow": 60]
        )
        
        // 认证失败
        SecurityLogger.shared.logAuthenticationFailure(
            reason: "Invalid credentials",
            username: "admin"
        )
        
        // 授权失败
        SecurityLogger.shared.logAuthorizationFailure(
            reason: "Insufficient permissions",
            userId: "user123",
            resource: "/admin/settings"
        )
        
        // 速率限制
        SecurityLogger.shared.logRateLimitExceeded(
            endpoint: "/api/login",
            limit: 5,
            window: 60,
            identifier: "192.168.1.1"
        )
        
        // 无效令牌
        SecurityLogger.shared.logInvalidToken(
            token: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.invalid.token",
            reason: "Token expired"
        )
        
        // CSRF 攻击
        SecurityLogger.shared.logCSRFAttempt(
            endpoint: "/api/transfer",
            token: "invalid-csrf-token"
        )
        
        // SQL 注入
        SecurityLogger.shared.logSQLInjectionAttempt(
            input: "'; DROP TABLE users; --",
            pattern: "SQL injection pattern detected"
        )
        
        // XSS 攻击
        SecurityLogger.shared.logXSSAttempt(
            input: "<script>alert('XSS')</script>",
            pattern: "XSS pattern detected"
        )
        
        // 文件上传攻击
        SecurityLogger.shared.logFileUploadAttempt(
            filename: "malicious.php",
            size: 1024,
            allowedTypes: ["jpg", "png", "gif"],
            actualType: "php"
        )
        
        // 暴力破解
        SecurityLogger.shared.logBruteForceAttempt(
            identifier: "192.168.1.1",
            attempts: 50,
            timeWindow: 300
        )
    }
    
    static func performanceMonitoringDemo() {
        print("\n📊 Performance Monitoring Demo")
        print("------------------------------")
        
        // 模拟一些性能监控
        FMLogger.shared.logInfo("Starting performance test", category: "performance")
        
        // 模拟内存使用
        FMLogger.shared.logMemoryUsage(45.2)
        
        // 模拟缓存操作
        FMLogger.shared.logCacheOperation("set", key: "user_profile_12345", size: 1024)
        FMLogger.shared.logCacheOperation("get", key: "user_profile_12345")
        FMLogger.shared.logCacheOperation("delete", key: "user_profile_12345")
        
        FMLogger.shared.logInfo("Performance test completed", category: "performance")
    }
    
    static func networkLoggingDemo() {
        print("\n🌐 Network Logging Demo")
        print("-----------------------")
        
        // 模拟网络请求
        FMLogger.shared.logNetworkRequest(
            "https://api.example.com/users",
            method: "GET",
            headers: ["Authorization": "Bearer secret-token-12345", "Content-Type": "application/json"]
        )
        
        // 模拟网络响应
        FMLogger.shared.logNetworkResponse(
            "https://api.example.com/users",
            statusCode: 200,
            responseTime: 0.245
        )
        
        // 模拟失败的请求
        FMLogger.shared.logNetworkRequest(
            "https://api.example.com/users/999",
            method: "POST",
            headers: ["Authorization": "Bearer secret-token-12345"]
        )
        
        FMLogger.shared.logNetworkResponse(
            "https://api.example.com/users/999",
            statusCode: 404,
            responseTime: 0.189
        )
    }
    
    static func fileLoggingDemo() {
        print("\n📁 File Logging Demo")
        print("--------------------")
        
        // 创建临时文件用于演示
        let tempDir = FileManager.default.temporaryDirectory
        let logFile = tempDir.appendingPathComponent("fmlogger_demo.log")
        
        // 配置文件日志
        let fileConfig = LoggerConfiguration(
            destinations: [.file(logFile)],
            minLevel: .debug,
            enableSecurityLogging: true,
            enablePerformanceLogging: true
        )
        
        FMLogger.shared.updateConfiguration(fileConfig)
        
        // 写入一些日志到文件
        FMLogger.shared.logInfo("Writing to file: \(logFile.path)", category: "file")
        FMLogger.shared.logDebug("Debug message to file", category: "file")
        FMLogger.shared.logWarning("Warning message to file", category: "file")
        FMLogger.shared.logError("Error message to file", category: "file")
        
        // 添加一些安全日志到文件
        SecurityLogger.shared.logUnsafeURL(
            url: "https://example.com/path?token=secret123&api_key=abc123",
            reason: "Testing file logging"
        )
        
        print("Logs written to: \(logFile.path)")
        
        // 恢复控制台日志
        FMLogger.shared.updateConfiguration(.development)
    }
}