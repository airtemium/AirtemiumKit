# Changelog

All notable changes to AirtemiumKit will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Nothing yet

### Changed
- Nothing yet

### Deprecated
- Nothing yet

### Removed
- Nothing yet

### Fixed
- Nothing yet

### Security
- Nothing yet

## [1.0.0] - 2024-01-XX

### Added
- **StoreKit Integration**
  - `Purchases` class with complete in-app purchase functionality
  - `getProducts()` method for retrieving product information
  - `buyProduct()` method for handling purchases
  - `purchaseProduct(by:)` comprehensive purchase method
  - Support for all purchase states and error handling

- **Firebase Remote Config**
  - `RemoteConfig` class for dynamic configuration management
  - `getRemoteConfigValue()` for single value retrieval
  - `getCachedValue()` for cached value access
  - `processBatch()` for batch processing multiple configurations
  - `processBatchMixed()` for mixed-type batch processing
  - Progress tracking and completion callbacks

- **REST Client**
  - `RestClient` universal HTTP client
  - Support for GET, POST, PUT, DELETE methods
  - `makeAuthenticatedRequest()` for JWT authentication
  - Custom endpoint configuration with `RestEndpoint`
  - Comprehensive error handling with `RestError` enum
  - Support for API response wrappers and pagination

- **UserDefaults Wrappers**
  - `@UserDefault` property wrapper for basic types
  - `@UserDefaultOptional` for optional values
  - `@UserDefaultCodable` for Codable objects
  - `@UserDefaultCodableOptional` for optional Codable objects
  - `BaseEntity` system with automatic save/load functionality
  - Composite key system: `{id}_{className}_{fieldKey}`

- **Analytics**
  - `Analytics` class for event tracking
  - `trackEvent()` method with parameters
  - `setUserProperty()` for user data
  - `setUserId()` for user identification

- **Authentication**
  - `Authentication` class for OAuth integration
  - `JWT` utilities for token generation and validation
  - Support for Google OAuth authentication

- **Models and Data Structures**
  - `StorePurchaseState` and `StoreManagerPurchaseState` enums
  - `TariffModel` for product information
  - `RCRouting`, `RCServers`, `RCSettings` for Remote Config
  - `RestEndpoint`, `RestError`, `APIResponse` for REST client
  - `UserDefaultField` for BaseEntity integration

### Technical Details
- **Platform Support**: iOS 15.0+, macOS 12.0+
- **Swift Version**: 5.7+
- **Dependencies**: Firebase, Alamofire, SwiftyStoreKit
- **Architecture**: Modular design with clear separation of concerns
- **Thread Safety**: Full concurrency support with Sendable protocols
- **Error Handling**: Comprehensive error states and recovery

### Documentation
- Complete README.md with usage examples
- Inline code documentation
- Versioning guide (VERSIONING.md)
- Changelog tracking

---

## Version History

- **v1.0.0** (2024-01-XX): Initial release with all core functionality
