//
//  RemoteConfigModel.swift
//  AirtemiumKit
//
//  Created by Artem Yankovsky on 27.09.2025.
//

import Foundation

// MARK: - RCRouting

public struct RCRouting: Codable {
    public let Routes: [RCRoute]
    public let Strategy: String
    public let IsEnabled: Bool

    public enum CodingKeys: String, CodingKey {
        case Routes = "routes"
        case Strategy = "strategy"
        case IsEnabled = "is_enabled"
    }
}

// MARK: - RCRoute

public struct RCRoute: Codable {
    public let Title: String
    public let IsEnabled: Bool
    public let Domain: [String]
    public let IPs: [String]
    
    public enum CodingKeys: String, CodingKey {
        case Title = "title"
        case IsEnabled = "is_enabled"
        case Domain = "domain"
        case IPs = "ips"
    }
}

// MARK: - RCServers

public struct RCServers: Codable {
    public let Servers: [String]
    
    public enum CodingKeys: String, CodingKey {
        case Servers = "servers"
    }
}

// MARK: - RCSettings

public struct RCSettings: Codable {
    public let Currency: String
    public let DNS: [String]
    public let IPv6: Bool
    
    public enum CodingKeys: String, CodingKey {
        case Currency = "currency"
        case DNS = "dns"
        case IPv6 = "ipv6"
    }
}

// MARK: - RCURLs

public struct RCURLs: Codable {
    public let Pages: [RCURLPage]
    
    public enum CodingKeys: String, CodingKey {
        case Pages = "pages"
    }
}

// MARK: - RCURLPage

public struct RCURLPage: Codable {
    public let Name: String
    public let URL: String
    
    public enum CodingKeys: String, CodingKey {
        case Name = "name"
        case URL = "url"
    }
}

// MARK: - RCPaymentSystems

public struct RCPaymentSystems: Codable {
    public let Methods: [String]
    
    public enum CodingKeys: String, CodingKey {
        case Methods = "methods"
    }
}
