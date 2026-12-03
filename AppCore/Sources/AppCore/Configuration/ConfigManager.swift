import Foundation

@MainActor
public protocol ConfigService {
    func fetch(version: Int, headers: [String: String]) async throws -> Config
}

@MainActor
public struct APIConfigService: ConfigService {
    private let client: APIClient

    public init(client: APIClient = APIClient()) {
        self.client = client
    }

    public func fetch(version: Int, headers: [String: String]) async throws -> Config {
        var headers = headers
        headers[APIClient.Headers.version.rawValue] = String(version)
        return try await client.request(url: .config, headers: headers)
    }
}

@MainActor
public struct ConfigManager {
    private let loadData: () -> Data?
    private let saveData: (Data) -> Void
    private let service: any ConfigService
    private let resetState = ResetState()

    private final class ResetState {
        var generation = 0
    }

    public init(
        loadData: @escaping () -> Data?,
        saveData: @escaping (Data) -> Void,
        client: APIClient = APIClient(),
        service: (any ConfigService)? = nil
    ) {
        self.loadData = loadData
        self.saveData = saveData
        self.service = service ?? APIConfigService(client: client)
    }

    /// Stores a config only when it is newer than the stored config.
    @discardableResult
    public func store(config: Config) -> Bool {
        guard config.validate() else { return false }
        let storedConfig = currentConfig()
        guard storedConfig.map({ $0.version < config.version }) ?? true,
              let data = try? JSONEncoder().encode(config) else { return false }
        saveData(data)
        return true
    }

    /// Replaces the stored configuration, including with an older version.
    @discardableResult
    public func reset(config: Config) -> Bool {
        guard config.validate(), let data = try? JSONEncoder().encode(config) else { return false }
        resetState.generation += 1
        saveData(data)
        return true
    }

    @MainActor
    public func refresh(version: Int, headers: [String: String] = [:], log: EventLog) async {
        await refresh(log: log) {
            try await download(version: version, headers: headers)
        }
    }

    public func refresh(log: EventLog, fetch: @MainActor () async throws -> Config) async {
        let generation = resetState.generation
        do {
            let config = try await fetch()
            guard generation == resetState.generation else { return }
            guard config.validate() else {
                log.record(.refreshRejected(reason: .missingDefaultLanguage))
                return
            }
            if store(config: config) {
                log.record(.refreshApplied(version: config.version))
            } else {
                log.record(.refreshIgnored(version: config.version))
            }
        } catch APIError.decodingError(let error) {
            let reason: LogEvent.RejectionReason
            if case DecodingError.dataCorrupted = error {
                reason = .invalidJSON
            } else {
                reason = .invalidConfig
            }
            log.record(.refreshRejected(reason: reason))
        } catch DecodingError.dataCorrupted {
            log.record(.refreshRejected(reason: .invalidJSON))
        } catch is DecodingError {
            log.record(.refreshRejected(reason: .invalidConfig))
        } catch {
            log.record(.refreshRejected(reason: .requestFailed))
        }
    }

    public func currentConfig() -> Config? {
        guard let data = loadData(),
              let config = try? JSONDecoder().decode(Config.self, from: data),
              config.validate() else { return nil }
        return config
    }

    public func appliedVersion() -> Int? {
        currentConfig()?.version
    }

    @MainActor public func download(version: Int, headers: [String: String] = [:]) async throws -> Config {
        try await service.fetch(version: version, headers: headers)
    }
}
