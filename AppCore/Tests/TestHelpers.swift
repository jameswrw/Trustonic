//
//  TestHelpers.swift
//  AppCore
//
//  Created by James Weatherley on 01/12/2026.
//

import Foundation
@testable import AppCore

struct TestHelpers {
    func session(testFlag: TestFlag = .partnerApp, defaultVersion: Int = 7) -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        configuration.httpAdditionalHeaders = [
            APIClient.Headers.testFlag.rawValue: testFlag.rawValue,
            APIClient.Headers.version.rawValue: String(defaultVersion)
        ]
        return URLSession(configuration: configuration)
    }
}
