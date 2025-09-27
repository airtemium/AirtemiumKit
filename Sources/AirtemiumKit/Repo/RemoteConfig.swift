//
//  RemoteConfig.swift
//  AirtemiumKit
//
//  Created by Artem Yankovsky on 27.09.2025.
//

import Foundation
@preconcurrency import FirebaseRemoteConfig

public final class RemoteConfig: @unchecked Sendable {
    public static let shared = RemoteConfig()
    
    private let _remoteConfig: FirebaseRemoteConfig.RemoteConfig
    private let _initializationQueue = DispatchQueue(label: "remoteconfig.init", attributes: .concurrent)
    
    private init() {
        print("*** _initRemoteConfig")
        
        _remoteConfig = FirebaseRemoteConfig.RemoteConfig.remoteConfig()
        
        // Set default settings
        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 0
        settings.fetchTimeout = 5
        _remoteConfig.configSettings = settings
    }
    
    // MARK: - Generic Method for Remote Config
    
    /// Universal method for getting and processing data from Remote Config
    /// - Parameters:
    ///   - key: Key in Remote Config (e.g., "servers", "routing", "settings")
    ///   - type: Structure type for decoding (must conform to Codable)
    ///   - completion: Closure with decoding result
    public func getRemoteConfigValue<T: Codable>(
        for key: String,
        type: T.Type,
        completion: @escaping @Sendable (Result<T?, Error>) -> Void)
    {
        print("*** getRemoteConfigValue for key: \(key)")
        
        let remoteConfig = _remoteConfig
        
        // First, try to get data from cache
        let jsonString = remoteConfig[key].stringValue
        if !jsonString.isEmpty {
            print("*** Found cached value for key: \(key)")
            _decodeJSON(jsonString, type: type, completion: completion)
            return
        }
        
        // If no data in cache, perform fetch
        print("*** Fetching remote config for key: \(key)")
        remoteConfig.fetch(withExpirationDuration: 5) { [weak self] status, error in
            if let error = error {
                print("*** RemoteConfig fetch error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            if status == .success {
                print("*** RemoteConfig fetch success, activating...")
                remoteConfig.activate { changed, error in
                    if let error = error {
                        print("*** RemoteConfig activate error: \(error.localizedDescription)")
                        completion(.failure(error))
                        return
                    }
                    
                    print("*** RemoteConfig activated, getting value for key: \(key)")
                    let jsonString = remoteConfig[key].stringValue
                    if !jsonString.isEmpty {
                        self?._decodeJSON(jsonString, type: type, completion: completion)
                    } else {
                        print("*** No value found for key: \(key)")
                        completion(.success(nil))
                    }
                }
            } else {
                print("*** RemoteConfig fetch failed with status: \(status.rawValue)")
                let error = NSError(domain: "RemoteConfigError", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to fetch remote config"])
                completion(.failure(error))
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func _decodeJSON<T: Codable>(
        _ jsonString: String,
        type: T.Type,
        completion: @escaping (Result<T?, Error>) -> Void)
    {
        print("*** _decodeJSON for type: \(type)")
        print("*** JSON string: \(jsonString)")
        
        let decoder = JSONDecoder()
        
        do {
            let data = try decoder.decode(type, from: Data(jsonString.utf8))
            print("*** Successfully decoded data")
            completion(.success(data))
        } catch {
            print("*** Failed to decode JSON: \(error.localizedDescription)")
            completion(.failure(error))
        }
    }
    
    // MARK: - Batch Processing Methods
    
    /// Batch processing result for a single item
    public struct BatchItemResult<T>: @unchecked Sendable {
        public let key: String
        public let value: T?
        public let error: Error?
        public let isSuccess: Bool
        
        public init(key: String, value: T?, error: Error?) {
            self.key = key
            self.value = value
            self.error = error
            self.isSuccess = error == nil && value != nil
        }
    }
    
    /// Batch processing configuration
    public struct BatchConfig {
        public let maxConcurrentOperations: Int
        public let timeout: TimeInterval
        
        public init(maxConcurrentOperations: Int = 3, timeout: TimeInterval = 10.0) {
            self.maxConcurrentOperations = maxConcurrentOperations
            self.timeout = timeout
        }
    }
    
    /// Process multiple Remote Config values in batch
    /// - Parameters:
    ///   - items: Dictionary of key-value pairs where key is Remote Config key and value is the type to decode
    ///   - config: Batch processing configuration
    ///   - progressCallback: Called for each completed item
    ///   - completion: Called when all items are processed
    public func processBatch<T: Codable>(
        items: [String: T.Type],
        config: BatchConfig = BatchConfig(),
        progressCallback: @escaping @Sendable (BatchItemResult<T>) -> Void,
        completion: @escaping @Sendable ([BatchItemResult<T>]) -> Void)
    {
        print("*** processBatch started with \(items.count) items")
        
        let dispatchGroup = DispatchGroup()
        let resultsQueue = DispatchQueue(label: "batch.results", attributes: .concurrent)
        var results: [BatchItemResult<T>] = []
        let semaphore = DispatchSemaphore(value: config.maxConcurrentOperations)
        
        for (key, type) in items {
            dispatchGroup.enter()
            
            DispatchQueue.global(qos: .userInitiated).async {
                semaphore.wait()
                
                self.getRemoteConfigValue(for: key, type: type) { result in
                    let itemResult: BatchItemResult<T>
                    
                    switch result {
                    case .success(let value):
                        itemResult = BatchItemResult(key: key, value: value, error: nil)
                    case .failure(let error):
                        itemResult = BatchItemResult(key: key, value: nil, error: error)
                    }
                    
                    resultsQueue.async(flags: .barrier) {
                        results.append(itemResult)
                    }
                    
                    progressCallback(itemResult)
                    
                    semaphore.signal()
                    dispatchGroup.leave()
                }
            }
        }
        
        dispatchGroup.notify(queue: .main) {
            print("*** processBatch completed with \(results.count) results")
            completion(results)
        }
    }
    
    
    /// Process multiple Remote Config values with different types
    /// - Parameters:
    ///   - items: Array of tuples with key and type information
    ///   - progressCallback: Called for each completed item
    ///   - completion: Called when all items are processed
    public func processBatchMixed(
        items: [(key: String, type: Any.Type)],
        progressCallback: @escaping @Sendable (String, Any?, Error?) -> Void,
        completion: @escaping @Sendable ([(key: String, value: Any?, error: Error?)]) -> Void)
    {
        print("*** processBatchMixed started with \(items.count) items")
        
        let dispatchGroup = DispatchGroup()
        let resultsQueue = DispatchQueue(label: "batch.mixed.results", attributes: .concurrent)
        var results: [(key: String, value: Any?, error: Error?)] = []
        
        for item in items {
            dispatchGroup.enter()
            
            DispatchQueue.global(qos: .userInitiated).async {
                // Use reflection to call the generic method
                self._processMixedItem(
                    key: item.key,
                    type: item.type,
                    completion: { value, error in
                        let result = (key: item.key, value: value, error: error)
                        
                        resultsQueue.async(flags: .barrier) {
                            results.append(result)
                        }
                        
                        progressCallback(item.key, value, error)
                        
                        dispatchGroup.leave()
                    }
                )
            }
        }
        
        dispatchGroup.notify(queue: .main) {
            print("*** processBatchMixed completed with \(results.count) results")
            completion(results)
        }
    }
    
    private func _processMixedItem(
        key: String,
        type: Any.Type,
        completion: @escaping (Any?, Error?) -> Void)
    {
        // This is a simplified implementation
        // In a real scenario, you might need more sophisticated type handling
        let remoteConfig = _remoteConfig
        let jsonString = remoteConfig[key].stringValue
        if !jsonString.isEmpty {
            
            // Try to decode as generic JSON first
            do {
                let jsonData = try JSONSerialization.jsonObject(with: Data(jsonString.utf8))
                completion(jsonData, nil)
            } catch {
                completion(nil, error)
            }
        } else {
            let error = NSError(domain: "RemoteConfigError", code: -3, userInfo: [NSLocalizedDescriptionKey: "No value found for key: \(key)"])
            completion(nil, error)
        }
    }
    
    // MARK: - Public Convenience Methods
    
    /// Get value from Remote Config with error handling
    /// - Parameters:
    ///   - key: Key in Remote Config
    ///   - type: Structure type for decoding
    ///   - completion: Closure with result
    public func getValue<T: Codable>(
        for key: String,
        type: T.Type,
        completion: @escaping @Sendable (T?) -> Void)
    {
        getRemoteConfigValue(for: key, type: type) { result in
            switch result {
            case .success(let value):
                completion(value)
            case .failure(let error):
                print("*** Error getting Remote Config value for key '\(key)': \(error.localizedDescription)")
                completion(nil)
            }
        }
    }
    
    /// Synchronous value retrieval from cache (without fetch)
    /// - Parameters:
    ///   - key: Key in Remote Config
    ///   - type: Structure type for decoding
    /// - Returns: Decoded value or nil
    public func getCachedValue<T: Codable>(for key: String, type: T.Type) -> T? {
        let remoteConfig = _remoteConfig
        let jsonString = remoteConfig[key].stringValue
        guard !jsonString.isEmpty else {
            return nil
        }
        
        let decoder = JSONDecoder()
        return try? decoder.decode(type, from: Data(jsonString.utf8))
    }
}
