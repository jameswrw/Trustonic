import Foundation
import AppCore

// Extension to handle app specific stuff, in particualr UserDefaults which handles downloaded config persistence.
// KeyChain would be an alternative, but this is a test app so I went the easier way.
// Here's a KeyChain example I wrote for another project: https://github.com/jameswrw/merchant-payout-app-challenge-ios/blob/main/ios-interview/Keychain/DeviceIdentifierPersistance.swift
extension ConfigManager {
    init(defaults: UserDefaults = .standard) {
        let key = "StoredConfig"
        self.init(
            loadData: { defaults.data(forKey: key) },
            saveData: { defaults.set($0, forKey: key) }
        )
    }

    var shippedConfigName: String { "ShippedConfig" }
    var storedConfigKey: String { "StoredConfig" }

    func storeShippedConfig() {
        guard let url = Bundle.main.url(forResource: shippedConfigName, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let config = try? JSONDecoder().decode(Config.self, from: data) else { return }
        store(config: config)
    }

    @MainActor
    func updateConfig(toVersion version: Int, log: EventLog) async {
        await refresh(
            version: version,
            headers: [APIClient.Headers.testFlag.rawValue: TestFlag.partnerApp.rawValue],
            log: log
        )
    }

    func download(config: DemoConfig) async -> Config? {
        await download(config: config, version: 7)
    }

    private func download(config: DemoConfig, version: Int) async -> Config? {
        let flag: TestFlag = switch config {
        case .partnerApp: .partnerApp
        case .partnerAppWithoutStoreID: .partnerAppWithoutStoreID
        case .helpPage: .helpPage
        case .callSupport: .callSupport
        case .noAction: .noAction
        case .featureOff: .featureOff
        case .missingTranslation: .missingTranslation
        case .invalidConfig: .invalidJSON
        }

        do {
            return try await download(
                version: version,
                headers: [APIClient.Headers.testFlag.rawValue: flag.rawValue]
            )
        } catch {
            print(error)
            return nil
        }
    }
}
