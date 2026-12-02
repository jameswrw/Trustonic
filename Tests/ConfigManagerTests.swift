import Foundation
import Testing
import AppCore
@testable import Trustonic

@MainActor
struct ConfigManagerTests {
    let defaults = UserDefaults()
    
    @Test func `stores shipped config when no config exists`() throws {
        let manager = ConfigManager()
        defer {
            defaults.removeObject(forKey: manager.storedConfigKey)
        }

        let url = try #require(Bundle.main.url(forResource: manager.shippedConfigName, withExtension: "json"))
        let shippedData = try Data(contentsOf: url)
        let shippedConfig = try JSONDecoder().decode(Config.self, from: shippedData)

        manager.storeShippedConfig()

        let storedData = try #require(defaults.data(forKey: manager.storedConfigKey))
        let storedConfig = try JSONDecoder().decode(Config.self, from: storedData)
        #expect(storedConfig.version == shippedConfig.version)
    }
    
    @Test func `stores shipped config when older config exists`() throws {
        let manager = ConfigManager()
        defer {
            defaults.removeObject(forKey: manager.storedConfigKey)
        }
        
        let url = try #require(Bundle.main.url(forResource: manager.shippedConfigName, withExtension: "json"))
        let shippedData = try Data(contentsOf: url)
        let shippedConfig = try JSONDecoder().decode(Config.self, from: shippedData)
        let oldConfig = MockConfig.validConfig(version: shippedConfig.version - 1)
        defaults.set(Data(oldConfig.utf8), forKey: manager.storedConfigKey)

        manager.storeShippedConfig()

        let storedData = try #require(defaults.data(forKey: manager.storedConfigKey))
        let storedConfig = try JSONDecoder().decode(Config.self, from: storedData)
        #expect(storedConfig.version == shippedConfig.version)
    }
    
    @Test func `dont replace newer stored config if shipped config is older`() throws {
        let manager = ConfigManager()
        defer {
            defaults.removeObject(forKey: manager.storedConfigKey)
        }
        
        let url = try #require(Bundle.main.url(forResource: manager.shippedConfigName, withExtension: "json"))
        let shippedData = try Data(contentsOf: url)
        let shippedConfig = try JSONDecoder().decode(Config.self, from: shippedData)
        let oldConfig = MockConfig.validConfig(version: shippedConfig.version + 1)
        defaults.set(Data(oldConfig.utf8), forKey: manager.storedConfigKey)

        manager.storeShippedConfig()

        let storedData = try #require(defaults.data(forKey: manager.storedConfigKey))
        let storedConfig = try JSONDecoder().decode(Config.self, from: storedData)
        #expect(storedConfig.version == shippedConfig.version + 1)
    }
}
