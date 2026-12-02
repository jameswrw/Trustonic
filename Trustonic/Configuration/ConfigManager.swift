//
//  ConfigManager.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import Foundation
import AppCore

struct ConfigManager {
    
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
        let storedConfig = UserDefaults.standard.data(forKey: storedConfigKey)
            .flatMap { try? JSONDecoder().decode(Config.self, from: $0) }
        if storedConfig == nil || storedConfig!.version < config.version,
           let data = try? JSONEncoder().encode(config) {
            UserDefaults.standard.set(data, forKey: storedConfigKey)
        }
    }
    
    func appliedVersion() -> Int? {
        let storedConfig = UserDefaults.standard.data(forKey: storedConfigKey)
            .flatMap { try? JSONDecoder().decode(Config.self, from: $0) }
        return storedConfig?.version
    }
}
