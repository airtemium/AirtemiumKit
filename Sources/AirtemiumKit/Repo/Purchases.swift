//
//  Purchases.swift
//  AirtemiumKit
//
//  Created by Artem Yankovsky on 23.09.2025.
//

import Foundation
import StoreKit
import SwiftyStoreKit

public final class Purchases {

    public static func completeTransactions() {
        SwiftyStoreKit.completeTransactions(atomically: true) { purchases in
            for purchase in purchases {
                switch purchase.transaction.transactionState {
                case .purchased, .restored:
                    if purchase.needsFinishTransaction {
                        SwiftyStoreKit.finishTransaction(purchase.transaction)
                    }
                default: break
                }
            }
        }
    }
    
    // MARK: - Get Products
    
    public static func getProducts(productIdentifiers: Set<String>, completion: @escaping (_ tariffs: [TariffModel]?) -> Void) {
        print("*** OBTAIN PRODUCTS")
        print(productIdentifiers)
        
        SwiftyStoreKit.retrieveProductsInfo(productIdentifiers) { result in
            print(result.error)
            
            var products = [TariffModel]()
            
            if result.retrievedProducts.count > 0 {
                print("** SUCCESS FETCHED IDS")
                print(result.retrievedProducts)
                
                for skProduct in result.retrievedProducts {
                    let tariff = TariffModel(
                        productID: skProduct.productIdentifier,
                        product: skProduct,
                        title: skProduct.localizedTitle,
                        description: skProduct.localizedDescription,
                        price: skProduct.price.stringValue,
                        localizedPrice: skProduct.localizedPrice
                    )
                    products.append(tariff)
                }
            }
            
            if result.invalidProductIDs.count > 0 {
                print("** FAILED TO FETCH IDS")
                print(result.invalidProductIDs)
            }
            
            completion(products)
        }
    }
    
    // MARK: - Buy Product
    
    public static func buyProduct(product: SKProduct, completion: @escaping (_ success: Bool, _ state: StoreManagerPurchaseState, _ transactionId: String?, _ error: Error?) -> Void) {
        print("*** buyProduct \(product.productIdentifier)")

        SwiftyStoreKit.purchaseProduct(product.productIdentifier, quantity: 1, atomically: true) { result in
            switch result {
                
            case .success(let purchase):
                print("*** BUY PRODUCT SUCCESS: \(purchase.productId)")
                print(purchase.transaction.transactionState)
                print(purchase.originalTransaction?.transactionIdentifier)
                print(purchase.transaction.transactionIdentifier)

                if let originalTransaction = purchase.originalTransaction, let tr = originalTransaction.transactionIdentifier {
                    completion(true, StoreManagerPurchaseState.Completed, tr, nil)
                    return
                } else {
                    var tr = purchase.transaction.transactionIdentifier
                    if tr == "0" {
                        tr = UUID().uuidString
                    }
                    
                    completion(true, StoreManagerPurchaseState.Completed, tr, nil)
                    return
                }
                
            case .deferred:
                print("*** BUY PRODUCT DEFERRED: Payment is pending approval")
                completion(false, StoreManagerPurchaseState.Unknown, nil, nil)
                
            case .error(let error):
                var state = StoreManagerPurchaseState.Unknown
                switch error.code {
                case .unknown:
                    print("*** BUY PRODUCT FAILED. Unknown error. Please contact support")
                    state = .Unknown
                case .clientInvalid:
                    print("*** BUY PRODUCT FAILED. Not allowed to make the payment")
                    state = .ClientInvalid
                case .paymentCancelled:
                    state = .PaymentCancelled
                    break
                case .paymentInvalid:
                    print("*** BUY PRODUCT FAILED. The purchase identifier was invalid")
                    state = .PaymentInvalid
                case .paymentNotAllowed:
                    print("*** BUY PRODUCT FAILED. The device is not allowed to make the payment")
                    state = .PaymentNotAllowed
                case .storeProductNotAvailable:
                    print("*** BUY PRODUCT FAILED. The product is not available in the current storefront")
                    state = .StoreProductNotAvailable
                case .cloudServicePermissionDenied:
                    print("*** BUY PRODUCT FAILED. Access to cloud service information is not allowed")
                    state = .CloudServicePermissionDenied
                case .cloudServiceNetworkConnectionFailed:
                    print("*** BUY PRODUCT FAILED. Could not connect to the network")
                    state = .CloudServiceNetworkConnectionFailed
                case .cloudServiceRevoked:
                    print("*** BUY PRODUCT FAILED. User has revoked permission to use this cloud service")
                    state = .CloudServiceRevoked
                default:
                    print((error as NSError).localizedDescription)
                }
                
                completion(false, state, nil, error)
            }
        }
    }
    
    // MARK: - Comprehensive Purchase Method
    
    public static func purchaseProduct(by productID: String, completion: @escaping (_ success: Bool, _ state: StoreManagerPurchaseState, _ transactionId: String?, _ error: Error?) -> Void) {
        print("*** COMPREHENSIVE PURCHASE: \(productID)")
        
        // First, get the product information
        getProducts(productIdentifiers: [productID]) { tariffs in
            guard let tariffs = tariffs, !tariffs.isEmpty else {
                print("*** PRODUCT NOT FOUND: \(productID)")
                completion(false, .StoreProductNotAvailable, nil, nil)
                return
            }
            
            guard let tariff = tariffs.first, let product = tariff.product else {
                print("*** PRODUCT NOT AVAILABLE: \(productID)")
                completion(false, .StoreProductNotAvailable, nil, nil)
                return
            }
            
            // Now purchase the product
            buyProduct(product: product) { success, state, transactionId, error in
                completion(success, state, transactionId, error)
            }
        }
    }

}
