import Foundation

public struct ConfigManager {
    private let loadData: () -> Data?
    private let saveData: (Data) -> Void
    private let client: APIClient

    public init(
        loadData: @escaping () -> Data?,
        saveData: @escaping (Data) -> Void,
        client: APIClient = APIClient()
    ) {
        self.loadData = loadData
        self.saveData = saveData
        self.client = client
    }

    /// Stores a config only when it is newer than the stored config.
    public func store(config: Config) {
        let storedConfig = loadData().flatMap { try? JSONDecoder().decode(Config.self, from: $0) }
        guard storedConfig.map({ $0.version < config.version }) ?? true,
              let data = try? JSONEncoder().encode(config) else { return }
        saveData(data)
    }

    public func appliedVersion() -> Int? {
        loadData().flatMap { try? JSONDecoder().decode(Config.self, from: $0) }?.version
    }

    @MainActor public func download(version: Int, headers: [String: String] = [:]) async throws -> Config {
        var headers = headers
        headers[APIClient.Headers.version.rawValue] = String(version)
        return try await client.request(url: .config, headers: headers)
    }
}
