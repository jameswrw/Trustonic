//
//  TestHelpers.swift
//  AppCore
//
//  Created by James Weatherley on 01/12/2026.
//

import Foundation
@testable import AppCore

struct TestHelpers {
    func session(testFlag: TestFlag = .none, defaultVersion: Int = 7) -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        configuration.httpAdditionalHeaders = [
            TrustonicAPI.Headers.testFlag.rawValue: testFlag.rawValue,
            TrustonicAPI.Headers.version.rawValue: String(defaultVersion)
        ]
        return URLSession(configuration: configuration)
    }
}
