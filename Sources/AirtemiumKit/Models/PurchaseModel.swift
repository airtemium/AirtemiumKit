//
//  PurchaseModel.swift
//  AirtemiumKit
//
//  Created by Artem Yankovsky on 23.09.2025.
//

import Foundation
import StoreKit

// MARK: - PurchaseState

public enum PurchaseState {
    case Unknown
    case PaymentCancelled
    case PaymentInvalid
    case PaymentNotAllowed
    case StoreProductNotAvailable
    case CloudServicePermissionDenied
    case CloudServiceNetworkConnectionFailed
    case CloudServiceRevoked
    case Completed
}

// MARK: - StorePurchaseState

public enum StorePurchaseState {
    case Skip
    case Failed
    case Purchased
}

// MARK: - StoreManagerPurchaseState

public enum StoreManagerPurchaseState {
    case Completed
    case Unknown
    case ClientInvalid
    case PaymentCancelled
    case PaymentInvalid
    case PaymentNotAllowed
    case StoreProductNotAvailable
    case CloudServicePermissionDenied
    case CloudServiceNetworkConnectionFailed
    case CloudServiceRevoked
    case RestoredSuccess
    case RestoredFailed
    case RestoredNothing
}

// MARK: - TariffModel

public struct TariffModel {
    public let productID: String
    public let product: SKProduct?
    public let title: String?
    public let description: String?
    public let price: String?
    public let localizedPrice: String?
    
    public init(productID: String, product: SKProduct? = nil, title: String? = nil, description: String? = nil, price: String? = nil, localizedPrice: String? = nil) {
        self.productID = productID
        self.product = product
        self.title = title
        self.description = description
        self.price = price
        self.localizedPrice = localizedPrice
    }
}
