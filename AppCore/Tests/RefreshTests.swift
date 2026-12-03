import Foundation
import Testing
@testable import AppCore

@MainActor
struct RefreshTests {
    private func config(_ version: Int, language: String = "en") throws -> Config {
        let json = #"{"version":\#(version),"defaultLanguage":"\#(language)","strings":{"en":{"title":"Version \#(version)"}}}"#
        return try JSONDecoder().decode(Config.self, from: Data(json.utf8))
    }

    @Test func overlappingRefreshesKeepNewerVersionWhenOlderFinishesLast() async throws {
        var stored: Data?
        let manager = ConfigManager(loadData: { stored }, saveData: { stored = $0 })
        let log = EventLog()
        var older: CheckedContinuation<Config, Error>?
        var newer: CheckedContinuation<Config, Error>?
        let oldConfig = try config(6)
        let newConfig = try config(8)

        let oldTask = Task { @MainActor in
            await manager.refresh(log: log) {
                try await withCheckedThrowingContinuation { older = $0 }
            }
        }
        let newTask = Task { @MainActor in
            await manager.refresh(log: log) {
                try await withCheckedThrowingContinuation { newer = $0 }
            }
        }
        while older == nil || newer == nil { await Task.yield() }
        newer?.resume(returning: newConfig)
        await newTask.value
        older?.resume(returning: oldConfig)
        await oldTask.value

        #expect(manager.currentConfig()?.version == 8)
        #expect(log.events.map(\.outcome) == [.refreshApplied(version: 8), .refreshIgnored(version: 6)])
    }

    @Test func corruptAndInvalidRefreshesPreserveLastGoodConfig() async throws {
        var stored: Data?
        let manager = ConfigManager(loadData: { stored }, saveData: { stored = $0 })
        let log = EventLog()
        #expect(manager.store(config: try config(8)))
        await manager.refresh(log: log) {
            try JSONDecoder().decode(Config.self, from: Data("{".utf8))
        }
        let invalid = try config(9, language: "fr")
        await manager.refresh(log: log) { invalid }
        #expect(manager.currentConfig()?.version == 8)
        #expect(log.events.map(\.outcome) == [.refreshRejected(reason: .invalidJSON), .refreshRejected(reason: .missingDefaultLanguage)])
    }

    @Test func invalidStoredDataDoesNotBlockAValidConfig() throws {
        var stored: Data? = Data(#"{"version":999,"defaultLanguage":"fr","strings":{"en":{}}}"#.utf8)
        let manager = ConfigManager(loadData: { stored }, saveData: { stored = $0 })
        #expect(manager.currentConfig()?.version == nil)
        #expect(manager.store(config: try config(7)))
        #expect(manager.currentConfig()?.version == 7)
    }
}
