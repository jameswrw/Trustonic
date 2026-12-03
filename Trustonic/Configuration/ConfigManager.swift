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

    func updateConfig(_ config: DemoConfig, toVersion version: Int, log: EventLog) async {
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
        await refresh(
            version: version,
            headers: [APIClient.Headers.testFlag.rawValue: flag.rawValue],
            log: log
        )
    }
}
