# AirtemiumKit

[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://github.com/your-username/AirtemiumKit)
[![Swift](https://img.shields.io/badge/swift-5.7-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-iOS%2015%2B%20%7C%20macOS%2012%2B-lightgrey.svg)](https://developer.apple.com)

A comprehensive Swift package providing essential utilities for iOS and macOS development, including StoreKit integration, Firebase Remote Config, REST client, and UserDefaults wrappers.

## Features

- 🛒 **StoreKit Integration** - Complete in-app purchase functionality
- 🔥 **Firebase Remote Config** - Dynamic configuration management
- 🌐 **REST Client** - Universal HTTP client with authentication
- 💾 **UserDefaults Wrappers** - Type-safe property wrappers for UserDefaults
- 📊 **Analytics** - Event tracking and analytics
- 🔐 **Authentication** - OAuth and JWT authentication

## Installation

Add AirtemiumKit to your project using Swift Package Manager:

```swift
dependencies: [
    .package(url: "https://github.com/your-username/AirtemiumKit.git", from: "1.0.0")
]
```

Or add it directly in Xcode:
1. File → Add Package Dependencies
2. Enter the repository URL: `https://github.com/your-username/AirtemiumKit.git`
3. Select version 1.0.0 or later

## Requirements

- iOS 15.0+ / macOS 12.0+
- Swift 5.7+
- Xcode 14.0+

## Usage

### StoreKit Integration

#### Purchases Class

The `Purchases` class provides comprehensive in-app purchase functionality.

```swift
import AirtemiumKit

// Get products
Purchases.getProducts(productIdentifiers: ["com.app.premium", "com.app.pro"]) { products in
    guard let products = products else { return }
    for product in products {
        print("Product: \(product.title ?? "Unknown") - \(product.localizedPrice ?? "N/A")")
    }
}

// Purchase a product
Purchases.buyProduct(productId: "com.app.premium") { success, state, error, transaction in
    if success {
        print("Purchase successful!")
    } else {
        print("Purchase failed: \(error?.localizedDescription ?? "Unknown error")")
    }
}

// Get product and purchase in one call
Purchases.purchaseProduct(by: "com.app.premium") { success, state, error, transaction in
    if success {
        print("Product purchased successfully!")
    }
}
```

#### Models

```swift
// StorePurchaseState enum
enum StorePurchaseState {
    case Skip
    case Failed
    case Purchased
}

// StoreManagerPurchaseState enum
enum StoreManagerPurchaseState {
    case Unknown
    case Purchased
    case Failed
    case Restored
    case Deferred
}

// TariffModel struct
struct TariffModel {
    let productID: String
    let product: SKProduct?
    let title: String?
    let description: String?
    let price: String?
    let localizedPrice: String?
}
```

### Firebase Remote Config

#### RemoteConfig Class

The `RemoteConfig` class provides dynamic configuration management with batch processing capabilities.

```swift
import AirtemiumKit

// Get single remote config value
RemoteConfig.shared.getRemoteConfigValue(for: "feature_flags", type: FeatureFlags.self) { result in
    switch result {
    case .success(let flags):
        print("Feature flags loaded: \(flags)")
    case .failure(let error):
        print("Error loading feature flags: \(error)")
    }
}

// Get cached value
RemoteConfig.shared.getCachedValue(for: "user_settings", type: UserSettings.self) { result in
    // Handle result
}

// Batch processing
let items = [
    "servers": RCServers.self,
    "routing": RCRouting.self,
    "settings": RCSettings.self
]

RemoteConfig.shared.processBatch(
    items: items,
    config: BatchConfig(maxConcurrent: 3),
    progressCallback: { result in
        print("Processed: \(result.key) - \(result.isSuccess ? "Success" : "Failed")")
    },
    completion: { results in
        print("Batch processing completed: \(results.count) items")
    }
)

// Mixed batch processing
RemoteConfig.shared.processBatchMixed(
    items: [
        ("servers", RCServers.self),
        ("routing", RCRouting.self),
        ("settings", RCSettings.self)
    ],
    config: BatchConfig(maxConcurrent: 2),
    progressCallback: { result in
        print("Mixed item processed: \(result.key)")
    },
    completion: { results in
        print("Mixed batch completed: \(results.count) items")
    }
)
```

#### Models

```swift
// RCRouting struct
struct RCRouting: Codable {
    let Routes: [RCRoute]
    let Strategy: String
    let IsEnabled: Bool
    
    enum CodingKeys: String, CodingKey {
        case Routes = "routes"
        case Strategy = "strategy"
        case IsEnabled = "is_enabled"
    }
}

// RCServers struct
struct RCServers: Codable {
    let Servers: [String]
}

// RCSettings struct
struct RCSettings: Codable {
    let Currency: String
    let DNS: [String]
    let IPv6: Bool
}

// RCURLs struct
struct RCURLs: Codable {
    let Pages: [RCURLPage]
}

// RCPaymentSystems struct
struct RCPaymentSystems: Codable {
    let Methods: [String]
}
```

### REST Client

#### RestClient Class

The `RestClient` class provides a universal HTTP client with authentication support.

```swift
import AirtemiumKit

// Basic GET request
RestClient.shared.get(
    url: "https://api.example.com/users",
    completion: { (users: [User]) in
        print("Users loaded: \(users.count)")
    },
    errorCompletion: { error in
        print("Error: \(error.localizedDescription)")
    }
)

// POST request with parameters
RestClient.shared.post(
    url: "https://api.example.com/users",
    parameters: ["name": "John", "email": "john@example.com"],
    completion: { (user: User) in
        print("User created: \(user.name)")
    },
    errorCompletion: { error in
        print("Error: \(error.localizedDescription)")
    }
)

// Authenticated request
RestClient.shared.makeAuthenticatedRequest(
    url: "https://api.example.com/profile",
    method: .get,
    token: "your-jwt-token",
    completion: { (profile: UserProfile) in
        print("Profile loaded: \(profile.name)")
    },
    errorCompletion: { error in
        print("Error: \(error.localizedDescription)")
    }
)

// Custom endpoint
let endpoint = RestEndpoint(
    url: "https://api.example.com/data",
    method: .put,
    parameters: ["key": "value"],
    encoding: .json,
    headers: ["Authorization": "Bearer token"],
    queue: .main,
    isDebug: true
)

RestClient.shared.makeRequest(
    endpoint: endpoint,
    completion: { (data: ApiResponse) in
        print("Data updated: \(data)")
    },
    errorCompletion: { error in
        print("Error: \(error.localizedDescription)")
    }
)
```

#### Models

```swift
// RestEndpoint struct
struct RestEndpoint {
    let url: String
    let method: HTTPMethod
    let parameters: Parameters?
    let encoding: ParameterEncoding
    let headers: HTTPHeaders?
    let queue: DispatchQueue
    let isDebug: Bool
}

// RestError enum
enum RestError: Error {
    case networkError(String)
    case decodingError(String)
    case encodingError(String)
    case invalidURL(String)
    case noData
    case unauthorized
    case forbidden
    case notFound
    case serverError(Int)
    case unknown
}

// APIResponse struct
struct APIResponse<T: Codable>: Codable {
    let data: T
    let status: String
    let message: String?
}

// PaginatedResponse struct
struct PaginatedResponse<T: Codable>: Codable {
    let data: [T]
    let pagination: Pagination
}

struct Pagination: Codable {
    let page: Int
    let limit: Int
    let total: Int
    let hasNext: Bool
}
```

### UserDefaults Wrappers

#### Property Wrappers

AirtemiumKit provides several property wrappers for UserDefaults integration:

```swift
import AirtemiumKit

// Basic UserDefault wrapper
struct AppConfig {
    @UserDefault(key: "app_name", defaultValue: "MyApp")
    var appName: String
    
    @UserDefault(key: "launch_count", defaultValue: 0)
    var launchCount: Int
    
    @UserDefault(key: "is_first_launch", defaultValue: true)
    var isFirstLaunch: Bool
}

// Optional UserDefault wrapper
struct UserSettings {
    @UserDefaultOptional(key: "user_email")
    var email: String?
    
    @UserDefaultOptional(key: "user_avatar")
    var avatar: String?
}

// Codable UserDefault wrapper
struct UserPreferences: Codable {
    let theme: String
    let language: String
    let notifications: Bool
}

struct AppState {
    @UserDefaultCodable(key: "user_preferences", defaultValue: UserPreferences(theme: "light", language: "en", notifications: true))
    var preferences: UserPreferences
}

// Optional Codable UserDefault wrapper
struct UserData {
    @UserDefaultCodableOptional(key: "user_profile")
    var profile: UserProfile?
}
```

#### BaseEntity System

The `BaseEntity` class provides automatic UserDefaults integration for data models:

```swift
import AirtemiumKit

// Define your entity
class UserEntity: BaseEntity {
    @UserDefaultField(key: "name", defaultValue: "", entityId: "")
    var name: String
    
    @UserDefaultField(key: "email", defaultValue: "", entityId: "")
    var email: String
    
    @UserDefaultField(key: "createdAt", defaultValue: Date(), entityId: "")
    var createdAt: Date
    
    @UserDefaultField(key: "updatedAt", defaultValue: Date(), entityId: "")
    var updatedAt: Date
}

// Usage
// Create and save user
let user1 = UserEntity(id: "user1")
user1.name = "John Doe"
user1.email = "john@example.com"
user1.createdAt = Date()
user1.updatedAt = Date()
user1.save() // Automatically saves with composite keys

// Load user by ID (automatic loading in constructor)
let loadedUser = UserEntity(id: "user1")
if !loadedUser.name.isEmpty {
    print("User loaded: \(loadedUser.name) (\(loadedUser.email))")
} else {
    print("User not found")
}

// Update user
if !loadedUser.name.isEmpty {
    loadedUser.name = "John Updated"
    loadedUser.email = "john.updated@example.com"
    loadedUser.updatedAt = Date()
    loadedUser.save() // Automatically saves all fields
}
```

#### Key Format

The `BaseEntity` system uses composite keys for data isolation:

```
{id}_{className}_{fieldKey}
```

Examples:
- `user1_UserEntity_name`
- `user1_UserEntity_email`
- `user1_UserEntity_createdAt`

### Analytics

#### Analytics Class

The `Analytics` class provides event tracking and analytics functionality.

```swift
import AirtemiumKit

// Track events
Analytics.trackEvent("user_login", parameters: ["method": "email"])
Analytics.trackEvent("purchase_completed", parameters: ["product_id": "premium", "price": 9.99])
Analytics.trackEvent("screen_view", parameters: ["screen_name": "home"])

// Set user properties
Analytics.setUserProperty("subscription_type", value: "premium")
Analytics.setUserProperty("user_level", value: "advanced")

// Set user ID
Analytics.setUserId("user123")
```

### Authentication

#### Authentication Class

The `Authentication` class provides OAuth and JWT authentication functionality.

```swift
import AirtemiumKit

// Google OAuth authentication
Authentication.authenticateWithGoogle { credential, error in
    if let error = error {
        print("Authentication failed: \(error.localizedDescription)")
    } else if let credential = credential {
        print("Authentication successful: \(credential)")
    }
}

// JWT token generation
let payload: [String: Any] = [
    "userId": "12345",
    "email": "user@example.com",
    "role": "user"
]
let secret = "your-secret-key"
let expiresIn: TimeInterval = 3600

if let jwtToken = JWT.createJWT(payload: payload, secret: secret, expiresIn: expiresIn) {
    print("JWT Token generated: \(jwtToken)")
} else {
    print("Failed to generate JWT token")
}
```

## Dependencies

- **SwiftyStoreKit** - StoreKit integration
- **Firebase** - Remote Config and Analytics
- **Alamofire** - HTTP networking
- **SwiftProtobuf** - Protocol Buffers support

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Support

For support, email support@airtemium.com or create an issue on GitHub.
