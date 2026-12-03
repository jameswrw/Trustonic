//
//  ConfigManager.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import Foundation
import AppCore

struct ConfigManager {
    
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    let shippedConfigName = "ShippedConfig"
    let storedConfigKey = "StoredConfig"

    /// Stores the shipped config in user defaults if there is either no config there already, or the existing one is an older version.
    func storeShippedConfig() {
        var shippedConfig: Config? = nil
        if let url = Bundle.main.url(forResource: shippedConfigName, withExtension: ".json"),
           let data = try? Data(contentsOf: url) {
            shippedConfig = try? JSONDecoder().decode(Config.self, from: data)
        }
        guard let shippedConfig else { return }
        
        store(config: shippedConfig)
    }
    
    
    /// Stores config in UserDefaults if is newer than the existing config (or there is no existing config)
    /// - Parameter config: Config to store
    func store(config: Config) {
        let storedConfig = defaults.data(forKey: storedConfigKey)
            .flatMap { try? JSONDecoder().decode(Config.self, from: $0) }
        if storedConfig == nil || storedConfig!.version < config.version,
           let data = try? JSONEncoder().encode(config) {
            defaults.set(data, forKey: storedConfigKey)
        }
    }
    
    func appliedVersion() -> Int? {
        let storedConfig = defaults.data(forKey: storedConfigKey)
            .flatMap { try? JSONDecoder().decode(Config.self, from: $0) }
        return storedConfig?.version
    }
    
    func updateConfig(toVersion version: Int) async {
        if let config = await download(config: .partnerApp, version: version) {
            store(config: config)
        }
    }
    
    func download(config: DemoConfig) async -> Config? {
        await download(config: config, version: 7)
    }
    
    private func download(config: DemoConfig, version: Int) async -> Config? {
        do {
            let headers = createHeaders(withConfig: config, version: version)
            let config: Config = try await APIClient().request(
                url: APIClient.TrustonicAPI.config,
                headers: headers
            )
            return config
        } catch {
            print(error)
        }
        return nil
    }
    
    private func createHeaders(withConfig config: DemoConfig, version: Int) -> [String: String] {
        var headers = [String: String]()
        headers[APIClient.Headers.version.rawValue] = String(version)
        
        headers[APIClient.Headers.testFlag.rawValue] = switch config {
        case .partnerApp:
            TestFlag.partnerApp.rawValue
        case .partnerAppWithoutStoreID:
            TestFlag.partnerAppWithoutStoreID.rawValue
        case .helpPage:
            TestFlag.helpPage.rawValue
        case .callSupport:
            TestFlag.callSupport.rawValue
        case .noAction:
            TestFlag.noAction.rawValue
        case .featureOff:
            TestFlag.featureOff.rawValue
        case .missingTranslation:
            TestFlag.missingTranslation.rawValue
        case .invalidConfig:
            TestFlag.invalidJSON.rawValue
        }
        return headers
    }
}
