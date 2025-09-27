//
//  RestClientModel.swift
//  AirtemiumKit
//
//  Created on 2024
//

import Foundation
import Alamofire

// MARK: - REST Endpoint Configuration

/// REST endpoint configuration
public struct RestEndpoint: @unchecked Sendable {
    public let url: String
    public let method: HTTPMethod
    public let parameters: Parameters?
    public let encoding: ParameterEncoding
    public let headers: HTTPHeaders?
    public let queue: DispatchQueue
    
    public init(
        url: String,
        method: HTTPMethod = .get,
        parameters: Parameters? = nil,
        encoding: ParameterEncoding = JSONEncoding.default,
        headers: HTTPHeaders? = nil,
        queue: DispatchQueue = .main
    ) {
        self.url = url
        self.method = method
        self.parameters = parameters
        self.encoding = encoding
        self.headers = headers
        self.queue = queue
    }
}

// MARK: - REST Error Types

/// REST error types
public enum RestError: Error, @unchecked Sendable {
    case networkError(underlying: AFError)
    case clientError(statusCode: Int, message: String)
    case serverError(statusCode: Int, message: String)
    case unknownError(message: String)
    
    public var localizedDescription: String {
        switch self {
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .clientError(let statusCode, let message):
            return "Client error (\(statusCode)): \(message)"
        case .serverError(let statusCode, let message):
            return "Server error (\(statusCode)): \(message)"
        case .unknownError(let message):
            return "Unknown error: \(message)"
        }
    }
}

// MARK: - REST Logger

/// REST logger for debugging
public final class RestLogger: @unchecked Sendable {
    
    public init() {}
    
    public func logRequest(endpoint: RestEndpoint) {
        print("🌐 REST Request: \(endpoint.method.rawValue) \(endpoint.url)")
        if let headers = endpoint.headers {
            print("📋 Headers: \(headers)")
        }
        if let parameters = endpoint.parameters {
            print("📦 Parameters: \(parameters)")
        }
    }
    
    public func logError(_ error: RestError) {
        print("❌ REST Error: \(error.localizedDescription)")
    }
}

// MARK: - Common Response Models

/// Standard API response wrapper
public struct APIResponse<T: Codable & Sendable>: Codable, @unchecked Sendable {
    public let success: Bool
    public let data: T?
    public let message: String?
    public let error: String?
    
    public init(success: Bool, data: T? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.data = data
        self.message = message
        self.error = error
    }
}

/// Pagination response wrapper
public struct PaginatedResponse<T: Codable & Sendable>: Codable, @unchecked Sendable {
    public let data: [T]
    public let page: Int
    public let limit: Int
    public let total: Int
    public let hasNext: Bool
    public let hasPrevious: Bool
    
    public init(data: [T], page: Int, limit: Int, total: Int, hasNext: Bool, hasPrevious: Bool) {
        self.data = data
        self.page = page
        self.limit = limit
        self.total = total
        self.hasNext = hasNext
        self.hasPrevious = hasPrevious
    }
}

// MARK: - Authentication Models

/// Login request model
public struct LoginRequest: Codable, @unchecked Sendable {
    public let email: String
    public let password: String
    
    public init(email: String, password: String) {
        self.email = email
        self.password = password
    }
}

/// Login response model
public struct LoginResponse: Codable, @unchecked Sendable {
    public let token: String
    public let refreshToken: String?
    public let expiresIn: Int?
    public let user: UserInfo?
    
    public init(token: String, refreshToken: String? = nil, expiresIn: Int? = nil, user: UserInfo? = nil) {
        self.token = token
        self.refreshToken = refreshToken
        self.expiresIn = expiresIn
        self.user = user
    }
}

/// User information model
public struct UserInfo: Codable, @unchecked Sendable {
    public let id: String
    public let email: String
    public let name: String?
    public let avatar: String?
    
    public init(id: String, email: String, name: String? = nil, avatar: String? = nil) {
        self.id = id
        self.email = email
        self.name = name
        self.avatar = avatar
    }
}

// MARK: - HTTP Status Extensions

public extension HTTPURLResponse {
    
    /// Check if response is successful
    var isSuccess: Bool {
        return statusCode >= 200 && statusCode < 300
    }
    
    /// Check if response is client error
    var isClientError: Bool {
        return statusCode >= 400 && statusCode < 500
    }
    
    /// Check if response is server error
    var isServerError: Bool {
        return statusCode >= 500 && statusCode < 600
    }
}
