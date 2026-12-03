import Foundation
import Testing
import AppCore
@testable import Trustonic

@MainActor
private final class IntegrationOpener: HelpOpener {
    var openedURLs: [URL] = []
    var requestedProducts: [String] = []
    var appStoreDestinations: [String?] = []

    func open(_ url: URL) async -> Bool {
        openedURLs.append(url)
        return false
    }

    func openStoreProduct(id: String) async -> Bool {
        requestedProducts.append(id)
        return false
    }

    func openAppStore(id: String?) async {
        appStoreDestinations.append(id)
    }
}

@MainActor
struct RequestHelpIntegrationTests {
    @Test func bundledConfigRefreshPersistenceLocalizationAndOpeningWorkTogether() async throws {
        let suiteName = "RequestHelpIntegrationTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let sessionConfiguration = URLSessionConfiguration.ephemeral
        sessionConfiguration.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: sessionConfiguration)
        defer { session.invalidateAndCancel() }
        let manager = ConfigManager(
            loadData: { defaults.data(forKey: "StoredConfig") },
            saveData: { defaults.set($0, forKey: "StoredConfig") },
            client: APIClient(urlSession: session)
        )
        manager.storeShippedConfig()
        let bundled = try #require(manager.currentConfig())
        let log = EventLog()
        let newVersion = bundled.version + 1

        await manager.updateConfig(.partnerApp, option: .valid, version: newVersion, latencyMilliseconds: 100, log: log)

        let reloaded = try #require(ConfigManager(defaults: defaults).currentConfig())
        #expect(reloaded.version == newVersion)
        #expect(log.events.map(\.outcome) == [.refreshApplied(version: newVersion)])

        let opener = IntegrationOpener()
        let spanish = RequestHelpViewModel(
            demoConfig: .partnerApp,
            config: reloaded,
            preferredLanguages: ["es-ES"],
            opener: opener,
            eventLog: log
        )
        #expect(spanish.requestHelpTitle() == "Solicitar ayuda")
        #expect(spanish.text(.installTitle) == "Instala la app asociada")
        #expect(spanish.text(.installButton) == "Install app")

        await spanish.performAction()
        #expect(opener.openedURLs.count == 1)
        guard case .install(let app) = spanish.presentation else {
            Issue.record("Expected the install sheet when the partner app cannot open")
            return
        }
        await spanish.install(app)
        #expect(opener.requestedProducts == ["id1234567890"])
        #expect(opener.appStoreDestinations == ["id1234567890"])
        #expect(opener.openedURLs.count == 1)

        let french = RequestHelpViewModel(
            demoConfig: .partnerApp,
            config: reloaded,
            preferredLanguages: ["fr-FR"],
            opener: opener,
            eventLog: log
        )
        #expect(french.requestHelpTitle() == "Request help")
        #expect(french.text(.installButton) == "Install app")
    }
}
