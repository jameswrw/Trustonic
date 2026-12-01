//
//  HTTPErrorTests.swift
//  AppCore
//
//  Created by James Weatherley on 01/12/2026.
//

import Testing
import Foundation
@testable import AppCore

struct HTTPErrorTests {

    let testHelpers = TestHelpers()
    
    @Test func `test 400 bad request error`() async throws {
        let session = testHelpers.session(testFlag: .returnBadRequest)
        defer { session.invalidateAndCancel() }

        let url = try #require(URL(string: "https://example.com/config"))
        let (data, response) = try await session.data(from: url)
        let httpResponse = try #require(response as? HTTPURLResponse)
        #expect(httpResponse.statusCode == 400)
        
        let errorResponse = try JSONDecoder().decode(HTTPErrorResponse.self, from: data)
        #expect(errorResponse.error == "Bad request")
    }
    
    @Test func `test 503 service unavailable error`() async throws {
        let session = testHelpers.session(testFlag: .returnServiceUnavailable)
        defer { session.invalidateAndCancel() }

        let url = try #require(URL(string: "https://example.com/config"))
        let (data, response) = try await session.data(from: url)
        let httpResponse = try #require(response as? HTTPURLResponse)
        #expect(httpResponse.statusCode == 503)
        
        let errorResponse = try JSONDecoder().decode(HTTPErrorResponse.self, from: data)
        #expect(errorResponse.error == "Service unavailable")
    }

}
