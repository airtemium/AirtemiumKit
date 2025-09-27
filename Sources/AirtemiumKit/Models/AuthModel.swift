//
//  AuthModel.swift
//  AirtemiumKit
//
//  Created by Artem Yankovsky on 27.09.2025.
//

import Foundation

// MARK: - AuthResult

public struct AuthResult {
    public let uid: String
    public let isAnonymous: Bool
    public let provider: AuthProvider
    public let email: String?
    
    public enum AuthProvider {
        case email
        case google
        case anonymous
    }
}
