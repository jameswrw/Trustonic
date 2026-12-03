import Foundation
import Testing
@testable import AppCore

@MainActor
private final class ControlledConfigService: ConfigService {
    var pending: [Int: CheckedContinuation<Config, Error>] = [:]

    func fetch(version: Int, headers: [String: String]) async throws -> Config {
        try await withCheckedThrowingContinuation { pending[version] = $0 }
    }
}

@MainActor
struct RefreshTests {
    private func config(_ version: Int, language: String = "en") throws -> Config {
        let json = #"{"version":\#(version),"defaultLanguage":"\#(language)","strings":{"en":{"title":"Version \#(version)"}}}"#
        return try JSONDecoder().decode(Config.self, from: Data(json.utf8))
    }

    @Test func overlappingRefreshesKeepNewerVersionWhenOlderFinishesLast() async throws {
        var stored: Data?
        let service = ControlledConfigService()
        let manager = ConfigManager(loadData: { stored }, saveData: { stored = $0 }, service: service)
        let log = EventLog()
        let oldConfig = try config(6)
        let newConfig = try config(8)

        let oldTask = Task { await manager.refresh(version: 6, log: log) }
        let newTask = Task { await manager.refresh(version: 8, log: log) }
        while service.pending[6] == nil || service.pending[8] == nil { await Task.yield() }
        service.pending.removeValue(forKey: 8)?.resume(returning: newConfig)
        await newTask.value
        service.pending.removeValue(forKey: 6)?.resume(returning: oldConfig)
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
