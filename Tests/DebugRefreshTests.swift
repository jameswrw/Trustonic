import Foundation
import Testing
import AppCore
@testable import Trustonic

@MainActor
struct DebugRefreshTests {
    @Test func openingUsesCurrentSnapshotWhileRefreshIsPending() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        var stored: Data?
        let manager = ConfigManager(
            loadData: { stored },
            saveData: { stored = $0 },
            client: APIClient(urlSession: session)
        )
        let shipped = try JSONDecoder().decode(Config.self, from: Data(MockConfig.validConfig(version: 7).utf8))
        #expect(manager.store(config: shipped))
        let model = DemoViewModel(configManager: manager)
        let options = DebugOptions(networkSpeed: 5_000, configVersion: 8)

        model.demoConfig = .helpPage
        model.startRefresh(with: options)
        #expect(model.isRefreshingSelection)
        let openScreenSnapshot = model.snapshot()
        #expect(openScreenSnapshot?.version == 7)
        await model.waitForLatestRefresh()
        #expect(openScreenSnapshot?.version == 7)
        #expect(!model.isRefreshingSelection)
        if case .page = model.snapshot()?.helpAction {} else {
            Issue.record("Expected the selected help page")
        }

        model.demoConfig = .callSupport
        options.configVersion = 9
        model.startRefresh(with: options)
        await model.waitForLatestRefresh()
        if case .phone = model.snapshot()?.helpAction {} else {
            Issue.record("Expected the selected support phone")
        }
    }

    @Test func overlappingRefreshesIgnoreOlderResponseThatFinishesLast() async {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        var stored: Data?
        let manager = ConfigManager(
            loadData: { stored },
            saveData: { stored = $0 },
            client: APIClient(urlSession: session)
        )
        let log = EventLog()
        let model = DemoViewModel(configManager: manager, eventLog: log)
        let options = DebugOptions(networkSpeed: 100, configVersion: 8)

        model.demoConfig = .helpPage
        model.startRefresh(with: options)
        model.demoConfig = .callSupport
        options.networkSpeed = 5_000
        options.configVersion = 9
        model.startRefresh(with: options)

        await model.waitForLatestRefresh()
        #expect(!model.isRefreshingSelection)
        #expect(log.events.map(\.outcome) == [
            .refreshApplied(version: 9),
            .refreshIgnored(version: 8)
        ])
        if case .phone = model.snapshot()?.helpAction {} else {
            Issue.record("Expected the last selected support phone")
        }
    }

    @Test func resetRestoresVersionOneAndAllowsNewerRefresh() async throws {
        var stored: Data?
        let manager = ConfigManager(loadData: { stored }, saveData: { stored = $0 })
        let newer = try JSONDecoder().decode(Config.self, from: Data(MockConfig.validConfig(version: 9).utf8))
        #expect(manager.store(config: newer))
        let model = DemoViewModel(configManager: manager)

        model.resetConfig()
        #expect(model.appliedVersion == 1)
        #expect(manager.currentConfig()?.version == 1)
        #expect(manager.store(config: newer))
        #expect(manager.appliedVersion() == 9)
    }

    @Test func speedSliderMapsToInverseLatency() {
        let options = DebugOptions(networkSpeed: 100)
        #expect(options.latencyMilliseconds == 5_000)
        options.networkSpeed = 5_000
        #expect(options.latencyMilliseconds == 100)
        options.networkSpeed = 2_550
        #expect(options.latencyMilliseconds == 2_550)
    }

    @Test func debugFailuresOverrideSelectedFixtureAndKeepLastGoodConfig() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        var stored: Data?
        let manager = ConfigManager(
            loadData: { stored },
            saveData: { stored = $0 },
            client: APIClient(urlSession: session)
        )
        let log = EventLog()
        await manager.updateConfig(.helpPage, option: .valid, version: 8, latencyMilliseconds: 100, log: log)
        #expect(manager.currentConfig()?.version == 8)
        if case .page = manager.currentConfig()?.helpAction {} else {
            Issue.record("Expected the selected help page fixture")
        }

        await manager.updateConfig(.helpPage, option: .invalidJSON, version: 9, latencyMilliseconds: 100, log: log)
        await manager.updateConfig(.helpPage, option: .invalidLanguage, version: 10, latencyMilliseconds: 100, log: log)
        #expect(manager.currentConfig()?.version == 8)
        #expect(log.events.map(\.outcome) == [
            .refreshApplied(version: 8),
            .refreshRejected(reason: .invalidJSON),
            .refreshRejected(reason: .missingDefaultLanguage)
        ])
    }

    @Test func demoFixturesIncludeNoActionAndMissingTranslation() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        var stored: Data?
        let manager = ConfigManager(
            loadData: { stored },
            saveData: { stored = $0 },
            client: APIClient(urlSession: session)
        )
        let log = EventLog()
        await manager.updateConfig(.noAction, option: .valid, version: 8, latencyMilliseconds: 100, log: log)
        let noAction = try #require(manager.currentConfig())
        #expect(noAction.features.requestHelp)
        if case nil = noAction.helpAction {} else { Issue.record("Expected no action") }
        await manager.updateConfig(.missingTranslation, option: .valid, version: 9, latencyMilliseconds: 100, log: log)
        let translated = try #require(manager.currentConfig())
        #expect(translated.helpText(.installButton, preferredLanguages: ["es"]) == "Install app")
        #expect(translated.helpText(.title, preferredLanguages: ["es"]) == "Solicitar ayuda")
    }
}
