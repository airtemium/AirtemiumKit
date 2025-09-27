//
//  AnalyticsModel.swift
//  AirtemiumKit
//
//  Created by Artem Yankovsky on 27.09.2025.
//

public struct AnalyticsEvent {
    public let name: String
    public let parameters: [String: Any]
    
    public init(name: String, parameters: [String: Any] = [:]) {
        self.name = name
        self.parameters = parameters
    }
}
