//
//  Analytics.swift
//  AirtemiumKit
//
//  Created by Artem Yankovsky on 27.09.2025.
//

import Foundation
import FirebaseAnalytics

/// Manager for sending custom events to Firebase Analytics
public final class AnalyticsManager: @unchecked Sendable {
    
    /// Singleton instance
    public static let shared = AnalyticsManager()
    
    private init() {}
    
    /// Sends custom event to Firebase Analytics
    /// - Parameters:
    ///   - eventName: Event name
    ///   - parameters: Event parameters (optional)
    public func logEvent(_ eventName: String, parameters: [String: Any]? = nil) {
        Analytics.logEvent(eventName, parameters: parameters)
        print("📊 Analytics Event: \(eventName)")
        if let params = parameters {
            print("📊 Parameters: \(params)")
        }
    }
    
    /// Sends event with predefined parameters
    /// - Parameters:
    ///   - event: Predefined event
    public func logEvent(_ event: AnalyticsEvent) {
        Analytics.logEvent(event.name, parameters: event.parameters)
        print("📊 Analytics Event: \(event.name)")
        if !event.parameters.isEmpty {
            print("📊 Parameters: \(event.parameters)")
        }
    }
    
    /// Sets user properties
    /// - Parameters:
    ///   - value: Property value
    ///   - name: Property name
    public func setUserProperty(_ value: String?, forName name: String) {
        Analytics.setUserProperty(value, forName: name)
        print("📊 User Property Set: \(name) = \(value ?? "nil")")
    }
    
    /// Sets user ID
    /// - Parameter userID: User ID
    public func setUserID(_ userID: String?) {
        Analytics.setUserID(userID)
        print("📊 User ID Set: \(userID ?? "nil")")
    }
    
    /// Sends screen view event
    /// - Parameters:
    ///   - screenName: Screen name
    ///   - screenClass: Screen class (optional)
    public func logScreenView(screenName: String, screenClass: String? = nil) {
        var parameters: [String: Any] = [
            AnalyticsParameterScreenName: screenName
        ]
        
        if let screenClass = screenClass {
            parameters[AnalyticsParameterScreenClass] = screenClass
        }
        
        Analytics.logEvent(AnalyticsEventScreenView, parameters: parameters)
        print("📊 Screen View: \(screenName)")
    }
    
    /// Sends purchase event
    /// - Parameters:
    ///   - itemID: Item ID
    ///   - itemName: Item name
    ///   - category: Item category
    ///   - quantity: Quantity
    ///   - price: Price
    ///   - currency: Currency
    public func logPurchase(itemID: String, itemName: String, category: String, quantity: Int, price: Double, currency: String = "USD") {
        let parameters: [String: Any] = [
            AnalyticsParameterItemID: itemID,
            AnalyticsParameterItemName: itemName,
            AnalyticsParameterItemCategory: category,
            AnalyticsParameterQuantity: quantity,
            AnalyticsParameterPrice: price,
            AnalyticsParameterCurrency: currency
        ]
        
        Analytics.logEvent(AnalyticsEventPurchase, parameters: parameters)
        print("📊 Purchase Event: \(itemName) - \(price) \(currency)")
    }
    
    /// Sends login event
    /// - Parameter method: Login method (email, google, anonymous)
    public func logLogin(method: String) {
        Analytics.logEvent(AnalyticsEventLogin, parameters: [AnalyticsParameterMethod: method])
        print("📊 Login Event: \(method)")
    }
    
    /// Sends sign up event
    /// - Parameter method: Sign up method
    public func logSignUp(method: String) {
        Analytics.logEvent(AnalyticsEventSignUp, parameters: [AnalyticsParameterMethod: method])
        print("📊 Sign Up Event: \(method)")
    }
}
