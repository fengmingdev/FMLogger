# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-11-17

### Added
- Initial release of FMLogger framework
- Unified logging system with multiple log levels (DEBUG, INFO, WARNING, ERROR, CRITICAL)
- Multi-platform support (iOS, macOS, tvOS, watchOS)
- Multiple output destinations (console, file, OSLog, custom)
- Built-in security features with sensitive data sanitization
- Performance monitoring capabilities
- Flexible configuration system with environment presets
- SecurityLogger module for security-specific logging
- Comprehensive test coverage (>90%)
- Demo application showcasing all features
- Full documentation and examples

### Changed
- Refactored from UnifiedLogger to FMLogger with improved architecture
- Enhanced API design following Swift best practices
- Improved performance and memory management
- Better error handling and recovery mechanisms

### Security
- Implemented automatic sensitive data detection and sanitization
- Added protection for URLs, tokens, passwords, and API keys
- Enhanced security logging for common attack patterns
- Added rate limiting and brute force detection logging

### Performance
- Optimized for minimal performance impact (<1ms logging latency)
- Implemented asynchronous logging with configurable sync/async modes
- Added memory-efficient batch processing for file operations
- Enhanced file rotation and storage management

### Compatibility
- Swift 5.9+ support
- iOS 13.0+, macOS 10.15+, tvOS 13.0+, watchOS 6.0+
- Swift Package Manager integration
- Backward compatibility considerations for future updates