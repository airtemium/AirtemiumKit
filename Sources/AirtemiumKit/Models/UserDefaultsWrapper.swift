//
//  UserDefaultsWrapper.swift
//  AirtemiumKit
//
//  Created on 2024
//

import Foundation

/// Universal property wrapper for UserDefaults storage
@propertyWrapper
public struct UserDefault<T> {
    public let key: String
    public let defaultValue: T
    
    public init(key: String, defaultValue: T) {
        self.key = key
        self.defaultValue = defaultValue
    }
    
    public var wrappedValue: T {
        get {
            return UserDefaults.standard.object(forKey: key) as? T ?? defaultValue
        }
        set {
            UserDefaults.standard.set(newValue, forKey: key)
        }
    }
}

/// Property wrapper for optional UserDefaults storage
@propertyWrapper
public struct UserDefaultOptional<T> {
    public let key: String
    
    public init(key: String) {
        self.key = key
    }
    
    public var wrappedValue: T? {
        get {
            return UserDefaults.standard.object(forKey: key) as? T
        }
        set {
            if let newValue = newValue {
                UserDefaults.standard.set(newValue, forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
    }
}

/// Property wrapper for UserDefaults with Codable support
@propertyWrapper
public struct UserDefaultCodable<T: Codable> {
    public let key: String
    public let defaultValue: T
    
    public init(key: String, defaultValue: T) {
        self.key = key
        self.defaultValue = defaultValue
    }
    
    public var wrappedValue: T {
        get {
            guard let data = UserDefaults.standard.data(forKey: key),
                  let value = try? JSONDecoder().decode(T.self, from: data) else {
                return defaultValue
            }
            return value
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: key)
            }
        }
    }
}

/// Property wrapper for UserDefaults with Codable support (optional)
@propertyWrapper
public struct UserDefaultCodableOptional<T: Codable> {
    public let key: String
    
    public init(key: String) {
        self.key = key
    }
    
    public var wrappedValue: T? {
        get {
            guard let data = UserDefaults.standard.data(forKey: key),
                  let value = try? JSONDecoder().decode(T.self, from: data) else {
                return nil
            }
            return value
        }
        set {
            if let newValue = newValue {
                if let data = try? JSONEncoder().encode(newValue) {
                    UserDefaults.standard.set(data, forKey: key)
                }
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
    }
}

// MARK: - Base Entity System

/// Base class for entities that can be stored in UserDefaults
open class BaseEntity: NSObject {
    public let id: String
    
    public required init(id: String) {
        self.id = id
        super.init()
        
        // Automatically load data from UserDefaults when created with ID
        self.loadFromUserDefaults()
    }
    
    /// Load data from UserDefaults
    private func loadFromUserDefaults() {
        // Use reflection to get all properties and load them from UserDefaults
        let mirror = Mirror(reflecting: self)
        let className = String(describing: type(of: self))
        
        for child in mirror.children {
            if let propertyName = child.label,
               let userDefaultField = child.value as? any UserDefaultFieldProtocol {
                // Load value from UserDefaults using composite key: id + class name + field name
                let fullKey = "\(self.id)_\(className)_\(userDefaultField.key)"
                if let value = UserDefaults.standard.object(forKey: fullKey) {
                    // Set the value back to the property
                    self.setValue(value, forKey: propertyName)
                }
            }
        }
    }
    
    /// Save entity to UserDefaults
    public func save() {
        // Use reflection to get all properties and save them to UserDefaults
        let mirror = Mirror(reflecting: self)
        let className = String(describing: type(of: self))
        
        for child in mirror.children {
            if let propertyName = child.label,
               let userDefaultField = child.value as? any UserDefaultFieldProtocol {
                // Get the current value and save it to UserDefaults using composite key
                let fullKey = "\(self.id)_\(className)_\(userDefaultField.key)"
                if let value = self.value(forKey: propertyName) {
                    UserDefaults.standard.set(value, forKey: fullKey)
                }
            }
        }
    }
    
    /// Check if entity has meaningful data
    private func hasData() -> Bool {
        let mirror = Mirror(reflecting: self)
        for child in mirror.children {
            if let propertyName = child.label,
               let userDefaultField = child.value as? any UserDefaultFieldProtocol {
                if let value = self.value(forKey: propertyName) {
                    // Check if value is not empty/default
                    if let stringValue = value as? String, !stringValue.isEmpty {
                        return true
                    } else if let dateValue = value as? Date, dateValue != Date() {
                        return true
                    } else if !(value is String) && !(value is Date) {
                        return true
                    }
                }
            }
        }
        return false
    }
}

/// Protocol for UserDefaultField to enable reflection
protocol UserDefaultFieldProtocol {
    var key: String { get }
}

/// Property wrapper for BaseEntity fields
@propertyWrapper
public struct UserDefaultField<T>: UserDefaultFieldProtocol {
    public let key: String
    public let defaultValue: T
    public let entityId: String
    
    public init(key: String, defaultValue: T, entityId: String) {
        self.key = key
        self.defaultValue = defaultValue
        self.entityId = entityId
    }
    
    public var wrappedValue: T {
        get {
            let fullKey = "\(entityId)_\(key)"
            return UserDefaults.standard.object(forKey: fullKey) as? T ?? defaultValue
        }
        set {
            let fullKey = "\(entityId)_\(key)"
            UserDefaults.standard.set(newValue, forKey: fullKey)
        }
    }
}

// MARK: - Convenience Extensions

public extension UserDefault {
    
    /// Remove the value from UserDefaults
    func remove() {
        UserDefaults.standard.removeObject(forKey: key)
    }
    
    /// Check if value exists in UserDefaults
    var exists: Bool {
        return UserDefaults.standard.object(forKey: key) != nil
    }
}

public extension UserDefaultOptional {
    
    /// Remove the value from UserDefaults
    func remove() {
        UserDefaults.standard.removeObject(forKey: key)
    }
    
    /// Check if value exists in UserDefaults
    var exists: Bool {
        return UserDefaults.standard.object(forKey: key) != nil
    }
}

public extension UserDefaultCodable {
    
    /// Remove the value from UserDefaults
    func remove() {
        UserDefaults.standard.removeObject(forKey: key)
    }
    
    /// Check if value exists in UserDefaults
    var exists: Bool {
        return UserDefaults.standard.object(forKey: key) != nil
    }
}

public extension UserDefaultCodableOptional {
    
    /// Remove the value from UserDefaults
    func remove() {
        UserDefaults.standard.removeObject(forKey: key)
    }
    
    /// Check if value exists in UserDefaults
    var exists: Bool {
        return UserDefaults.standard.object(forKey: key) != nil
    }
}