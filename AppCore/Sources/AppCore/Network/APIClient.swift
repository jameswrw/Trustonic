//
//  APIClient.swift
//  AppCore
//
//  Created by James Weatherley on 02/12/2026.
//

import Foundation

public nonisolated struct APIClient: Sendable {
    
    public enum TrustonicAPI: String {
        case baseURL = "https://www.example.com"
        case config = "/config"
    }

    public enum Headers: String {
        case version = "Version"
        case testFlag = "TestFlag"
        case latency = "Mock-Latency-Milliseconds"
    }
    
    // accessToken is a convenience hack for the test and is only set on the first screen.
    // Don't complicate things with strict concurrency conformance.
    nonisolated(unsafe) static var accessToken = ""
    private let baseURL: URL?
    private let urlSession: URLSession
    
    public init(baseURL: URL? = URL(string: TrustonicAPI.baseURL.rawValue), urlSession: URLSession = .shared) {
        self.baseURL = baseURL
        self.urlSession = urlSession
    }
    
    public func request<T: Decodable>(
        url path: TrustonicAPI,
        headers: [String: String] = [:],
    ) async throws -> T {
        let request = try makeRequest(path: path.rawValue, headers: headers)
        
        do {
            let (data, response) = try await urlSession.data(for: request)
            
            guard let http = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard (200...299).contains(http.statusCode) else {
                throw APIError.httpError(http.statusCode, data)
            }
            
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch let error as APIError {
            throw error
        } catch {
            // Distinguish transport vs decoding when possible
            if (error as? URLError) != nil {
                throw APIError.transportError(error)
            } else if (error as? DecodingError) != nil {
                throw APIError.decodingError(error)
            } else {
                throw error
            }
        }
    }
    
    private func makeRequest(
        path: String,
        headers: [String: String]
    ) throws -> URLRequest {
        guard let baseURL = baseURL else { throw APIError.invalidURL }
        
        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)
        // Ensure we don’t lose any existing path on baseURL
        let existingPath = components?.path ?? ""
        let normalizedExisting = existingPath.hasSuffix("/") ? String(existingPath.dropLast()) : existingPath
        let normalizedPath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        components?.path = normalizedExisting.isEmpty ? "/\(normalizedPath)" : "\(normalizedExisting)/\(normalizedPath)"

        guard let url = components?.url else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.httpBody = nil
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        for header in headers {
            request.setValue(header.value, forHTTPHeaderField: header.key)
        }
        
        return request
    }
}
