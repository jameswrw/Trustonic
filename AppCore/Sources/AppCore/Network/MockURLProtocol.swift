//
//  MockURLProtocol.swift
//  AppCore
//
//  Created by James Weatherley on 01/12/2026.
//
import Foundation

public enum TestFlag: String {
    case partnerApp
    case helpPage
    case callSupport
    case noAction
    case featureOff
    case invalidJSON
    case missingTranslation
    case invalidAppStoreId
    case partnerAppWithoutStoreID
    case returnBadRequest
    case returnServiceUnavailable
}

struct HTTPErrorResponse: Codable {
    let error: String
}

public final class MockURLProtocol: URLProtocol, @unchecked Sendable {
    
    // MARK: - Registration
    let defaultVersion = 7
    
    public override class func canInit(with request: URLRequest) -> Bool {
        true
    }
    
    public override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }
    
    // MARK: - Request handling
    
    public override func startLoading() {
        let request = self.request
        guard let url = request.url else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }
        guard url.scheme?.lowercased() == "https" else {
            client?.urlProtocol(self, didFailWithError: URLError(.unsupportedURL))
            return
        }
        
        Task.detached {
            let client = self.client
            // Simulate network latency (500–2000 ms)
            let delayNs = UInt64.random(in: 500_000_000...2_000_000_000)
            try? await Task.sleep(nanoseconds: delayNs)
            
            let method = request.httpMethod ?? "GET"
            let path = url.path
            
            do {
                let (data, response) = try self.buildResponse(method: method, path: path, url: url, request: request)
                client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: data)
                client?.urlProtocolDidFinishLoading(self)
            } catch {
                client?.urlProtocol(self, didFailWithError: error)
            }
        }
    }
    
    public override func stopLoading() {}
    
    private func buildResponse(
        method: String,
        path: String,
        url: URL,
        request: URLRequest
    ) throws -> (Data, URLResponse) {
        switch (method, path) {
        case ("GET", "/config"):
            let testFlag = testFlag(request: request)
            let version = versionOverride(request: request) ?? defaultVersion
            
            switch testFlag {
            case .partnerApp:
                let config = MockConfig.validConfig(version: version)
                return try jsonResponse(url: url, statusCode: 200, body: config)
            case .returnBadRequest:
                return try jsonResponse(url: url, statusCode: 400, body: ["error": "Bad request"])
            case .returnServiceUnavailable:
                return try jsonResponse(url: url, statusCode: 503, body: ["error": "Service unavailable"])
            case .missingTranslation:
                return try jsonResponse(url: url, statusCode: 200, body: MockConfig.missingLanguage.rawValue)
            case .invalidJSON:
                return try jsonResponse(url: url, statusCode: 200, body: MockConfig.invalidJSON.rawValue)
            case .invalidAppStoreId:
                return try jsonResponse(url: url, statusCode: 200, body: MockConfig.invalidAppStoreId.rawValue)
            case .partnerAppWithoutStoreID:
                return try jsonResponse(url: url, statusCode: 200, body: MockConfig.partnerAppWithoutStoreID.rawValue)
            case .helpPage:
                return try jsonResponse(url: url, statusCode: 200, body: MockConfig.noApps.rawValue)
            case .callSupport:
                return try jsonResponse(url: url, statusCode: 200, body: MockConfig.onlySupportPhone.rawValue)
            case .noAction:
                return try jsonResponse(url: url, statusCode: 200, body: MockConfig.noAction.rawValue)
            case .featureOff:
                return try jsonResponse(url: url, statusCode: 200, body: MockConfig.featureOff.rawValue)
            }
        default:
            return try jsonResponse(url: url, statusCode: 404, body: ["error": "Not found"])
        }
    }
    
    private func jsonResponse(url: URL, statusCode: Int, body: Any) throws -> (Data, URLResponse) {
        let data: Data
        if let json = body as? String {
            data = Data(json.utf8)
        } else {
            data = try JSONSerialization.data(withJSONObject: body)
        }
        let response = HTTPURLResponse(
            url: url,
            statusCode: statusCode,
            httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]
        )!
        return (data, response)
    }
    
    private func testFlag(request: URLRequest) -> TestFlag {
        var testFlag:TestFlag? = nil
        let flag = request.value(forHTTPHeaderField: APIClient.Headers.testFlag.rawValue)
        if let flag {
            testFlag = TestFlag(rawValue: flag)
        }
        return testFlag ?? .partnerApp
    }
    
    private func versionOverride(request: URLRequest) -> Int? {
        var override: Int? = nil
        let version = request.value(forHTTPHeaderField: APIClient.Headers.version.rawValue)
        if let version {
            override = Int(version)
        }
        return override
    }
}

