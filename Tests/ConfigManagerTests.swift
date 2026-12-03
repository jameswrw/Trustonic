import Foundation
import Testing
import AppCore
@testable import Trustonic

@MainActor
struct ConfigManagerTests {
    let suiteName = "ConfigManagerTests.\(UUID().uuidString)"
    
    @Test func screenKeepsSnapshotWhileStoredConfigChanges() throws {
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let manager = ConfigManager(defaults: defaults)
        manager.storeShippedConfig()
        let initial = try #require(manager.currentConfig())
        let screen = RequestHelpViewModel(demoConfig: .partnerApp, config: initial)
        let newer = try JSONDecoder().decode(
            Config.self,
            from: Data(MockConfig.validConfig(version: initial.version + 1).utf8)
        )
        manager.store(config: newer)
        #expect(screen.config?.version == initial.version)
        #expect(manager.currentConfig()?.version == newer.version)
    }

    @Test func corruptStoredConfigIsReplacedByShippedConfig() throws {
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let manager = ConfigManager(defaults: defaults)
        defaults.set(Data("{".utf8), forKey: manager.storedConfigKey)
        manager.storeShippedConfig()
        #expect(manager.currentConfig()?.version != nil)
    }

    @Test func `stores shipped config when no config exists`() throws {
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        let manager = ConfigManager(defaults: defaults)
        defer {
            defaults.removePersistentDomain(forName: suiteName)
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
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        let manager = ConfigManager(defaults: defaults)
        defer {
            defaults.removePersistentDomain(forName: suiteName)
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
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        let manager = ConfigManager(defaults: defaults)
        defer {
            defaults.removePersistentDomain(forName: suiteName)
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
