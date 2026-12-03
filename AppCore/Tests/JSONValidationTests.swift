//
//  JSONValidationTests.swift
//  AppCore
//
//  Created by James Weatherley on 01/12/2026.
//

import Foundation
import Testing
@testable import AppCore

struct JSONValidationTests {
    
    let testHelpers = TestHelpers()

    @Test @MainActor func refreshRecordsOutcomesWithoutSensitiveValues() async {
        let session = testHelpers.session()
        defer { session.invalidateAndCancel() }
        var storedData: Data?
        let manager = ConfigManager(
            loadData: { storedData },
            saveData: { storedData = $0 },
            client: APIClient(urlSession: session)
        )
        let log = EventLog()

        await manager.refresh(version: 8, log: log)
        await manager.refresh(version: 6, log: log)
        await manager.refresh(
            version: 9,
            headers: [APIClient.Headers.testFlag.rawValue: TestFlag.invalidJSON.rawValue],
            log: log
        )
        await manager.refresh(
            version: 9,
            headers: [APIClient.Headers.testFlag.rawValue: TestFlag.missingTranslation.rawValue],
            log: log
        )
        log.record(.tapIgnored)

        #expect(log.events.map(\.outcome) == [
            .refreshApplied(version: 8),
            .refreshIgnored(version: 6),
            .refreshRejected,
            .refreshRejected,
            .tapIgnored
        ])
        #expect(manager.appliedVersion() == 8)
    }
    
    @Test(arguments: [
        TestFlag.partnerApp, .missingTranslation, .invalidAppStoreId,
        .partnerAppWithoutStoreID, .helpPage, .callSupport, .noAction, .featureOff
    ])
    func mockResponsesUseRequestedVersion(_ flag: TestFlag) async throws {
        let session = testHelpers.session(testFlag: flag, defaultVersion: 42)
        defer { session.invalidateAndCancel() }
        let url = try #require(URL(string: "https://example.com/config"))
        let (data, _) = try await session.data(from: url)
        let config = try JSONDecoder().decode(Config.self, from: data)
        #expect(config.version == 42)
    }

    @Test func `validate json config success`() async throws {
        
        let session = testHelpers.session()
        defer { session.invalidateAndCancel() }

        let url = try #require(URL(string: "https://example.com/config"))
        let (data, response) = try await session.data(from: url)
        let httpResponse = try #require(response as? HTTPURLResponse)
        #expect(httpResponse.statusCode == 200)
        
        let config = try JSONDecoder().decode(Config.self, from: data)
        #expect(config.validate())
        #expect(config.version == 7)
    }
    
    @Test func `validate json invalid url scheme`() async throws {
        let session = testHelpers.session()
        defer { session.invalidateAndCancel() }

        let url = try #require(URL(string: "http://example.com/config"))
        await #expect {
            try await session.data(from: url)
        } throws: { error in
            (error as? URLError)?.code == .unsupportedURL
        }
    }
    
    @Test func `validate json config missing language`() async throws {
        let session = testHelpers.session(testFlag: .missingTranslation)
        defer { session.invalidateAndCancel() }

        let url = try #require(URL(string: "https://example.com/config"))
        let (data, response) = try await session.data(from: url)
        let httpResponse = try #require(response as? HTTPURLResponse)
        #expect(httpResponse.statusCode == 200)
        
        let config = try JSONDecoder().decode(Config.self, from: data)
        #expect(!config.validate())
    }
    
    @Test func `validate json config invalid json`() async throws {
        let session = testHelpers.session(testFlag: .invalidJSON)
        defer { session.invalidateAndCancel() }

        let url = try #require(URL(string: "https://example.com/config"))
        let (data, response) = try await session.data(from: url)
        let httpResponse = try #require(response as? HTTPURLResponse)
        #expect(httpResponse.statusCode == 200)
        
        #expect(data == Data(MockConfig.invalidJSON.rawValue.utf8))
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(Config.self, from: data)
        }
    }
    
    @Test func `validate json config invalid app store id`() async throws {
        let session = testHelpers.session(testFlag: .invalidAppStoreId)
        defer { session.invalidateAndCancel() }

        let url = try #require(URL(string: "https://example.com/config"))
        let (data, response) = try await session.data(from: url)
        let httpResponse = try #require(response as? HTTPURLResponse)
        #expect(httpResponse.statusCode == 200)
        
        let config = try JSONDecoder().decode(Config.self, from: data)
        #expect(config.validate())
        #expect(config.apps.first(where: \.isHelpApp)?.appStoreId == nil)
    }
}
