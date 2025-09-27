//
//  RestClient.swift
//  AirtemiumKit
//
//  Created on 2024
//

import Foundation
import Alamofire

/// Universal REST client for making HTTP requests
public final class RestClient: @unchecked Sendable {
    
    // MARK: - Singleton
    public static let shared = RestClient()
    
    // MARK: - Private Properties
    private let session: Session
    private let logger: RestLogger?
    
    // MARK: - Initialization
    private init() {
        // Configure session with custom settings
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        
        self.session = Session(configuration: configuration)
        self.logger = RestLogger()
    }
    
    // MARK: - Public Methods
    
    /// Make a generic HTTP request
    /// - Parameters:
    ///   - endpoint: API endpoint configuration
    ///   - completion: Success completion handler
    ///   - errorCompletion: Error completion handler
    public func makeRequest<T: Codable & Sendable>(
        endpoint: RestEndpoint,
        completion: @escaping @Sendable (T) -> Void,
        errorCompletion: @escaping @Sendable (RestError) -> Void
    ) {
        logger?.logRequest(endpoint: endpoint)
        
        session.request(
            endpoint.url,
            method: endpoint.method,
            parameters: endpoint.parameters,
            encoding: endpoint.encoding,
            headers: endpoint.headers
        )
        .validate()
        .responseDecodable(of: T.self, queue: endpoint.queue) { [weak self] response in
            self?.handleResponse(response: response, completion: completion, errorCompletion: errorCompletion)
        }
    }
    
    /// Make a request with custom response handling
    /// - Parameters:
    ///   - endpoint: API endpoint configuration
    ///   - responseHandler: Custom response handler
    public func makeCustomRequest(
        endpoint: RestEndpoint,
        responseHandler: @escaping @Sendable (DataResponse<Data, AFError>) -> Void
    ) {
        logger?.logRequest(endpoint: endpoint)
        
        session.request(
            endpoint.url,
            method: endpoint.method,
            parameters: endpoint.parameters,
            encoding: endpoint.encoding,
            headers: endpoint.headers
        )
        .responseData(queue: endpoint.queue, completionHandler: responseHandler)
    }
    
    // MARK: - Private Methods
    
    private func handleResponse<T: Codable>(
        response: DataResponse<T, AFError>,
        completion: @escaping @Sendable (T) -> Void,
        errorCompletion: @escaping @Sendable (RestError) -> Void
    ) {
        switch response.result {
        case .success(let data):
            if let statusCode = response.response?.statusCode {
                switch statusCode {
                case 200...299:
                    completion(data)
                case 400...499:
                    let error = RestError.clientError(statusCode: statusCode, message: "Client error")
                    logger?.logError(error)
                    errorCompletion(error)
                case 500...599:
                    let error = RestError.serverError(statusCode: statusCode, message: "Server error")
                    logger?.logError(error)
                    errorCompletion(error)
                default:
                    let error = RestError.unknownError(message: "Unexpected status code: \(statusCode)")
                    logger?.logError(error)
                    errorCompletion(error)
                }
            } else {
                completion(data)
            }
            
        case .failure(let error):
            let restError = RestError.networkError(underlying: error)
            logger?.logError(restError)
            errorCompletion(restError)
        }
    }
}

// MARK: - Convenience Extensions

public extension RestClient {
    
    /// Make a GET request
    func get<T: Codable & Sendable>(
        url: String,
        headers: HTTPHeaders? = nil,
        completion: @escaping @Sendable (T) -> Void,
        errorCompletion: @escaping @Sendable (RestError) -> Void
    ) {
        let endpoint = RestEndpoint(url: url, method: .get, headers: headers)
        makeRequest(endpoint: endpoint, completion: completion, errorCompletion: errorCompletion)
    }
    
    /// Make a POST request
    func post<T: Codable & Sendable>(
        url: String,
        parameters: Parameters? = nil,
        headers: HTTPHeaders? = nil,
        completion: @escaping @Sendable (T) -> Void,
        errorCompletion: @escaping @Sendable (RestError) -> Void
    ) {
        let endpoint = RestEndpoint(
            url: url,
            method: .post,
            parameters: parameters,
            headers: headers
        )
        makeRequest(endpoint: endpoint, completion: completion, errorCompletion: errorCompletion)
    }
    
    /// Make a PUT request
    func put<T: Codable & Sendable>(
        url: String,
        parameters: Parameters? = nil,
        headers: HTTPHeaders? = nil,
        completion: @escaping @Sendable (T) -> Void,
        errorCompletion: @escaping @Sendable (RestError) -> Void
    ) {
        let endpoint = RestEndpoint(
            url: url,
            method: .put,
            parameters: parameters,
            headers: headers
        )
        makeRequest(endpoint: endpoint, completion: completion, errorCompletion: errorCompletion)
    }
    
    /// Make a DELETE request
    func delete<T: Codable & Sendable>(
        url: String,
        headers: HTTPHeaders? = nil,
        completion: @escaping @Sendable (T) -> Void,
        errorCompletion: @escaping @Sendable (RestError) -> Void
    ) {
        let endpoint = RestEndpoint(url: url, method: .delete, headers: headers)
        makeRequest(endpoint: endpoint, completion: completion, errorCompletion: errorCompletion)
    }
}

// MARK: - Authentication Extensions

public extension RestClient {
    
    /// Create headers with Bearer token
    static func createAuthHeaders(token: String) -> HTTPHeaders {
        return [
            "Content-Type": "application/json",
            "Accept": "application/json",
            "Authorization": "Bearer \(token)"
        ]
    }
    
    /// Create basic headers without authentication
    static func createBasicHeaders() -> HTTPHeaders {
        return [
            "Content-Type": "application/json",
            "Accept": "application/json"
        ]
    }
    
    /// Make authenticated request
    func makeAuthenticatedRequest<T: Codable & Sendable>(
        url: String,
        method: HTTPMethod = .get,
        parameters: Parameters? = nil,
        token: String,
        completion: @escaping @Sendable (T) -> Void,
        errorCompletion: @escaping @Sendable (RestError) -> Void
    ) {
        let headers = Self.createAuthHeaders(token: token)
        let endpoint = RestEndpoint(
            url: url,
            method: method,
            parameters: parameters,
            headers: headers
        )
        makeRequest(endpoint: endpoint, completion: completion, errorCompletion: errorCompletion)
    }
}