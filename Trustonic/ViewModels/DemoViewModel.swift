//
//  DemoViewModel.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import Observation
import Foundation
import AppCore

@Observable
class DemoViewModel {
    
    var demoConfig: DemoConfig = .partnerApp
    let configManager: ConfigManager
    let eventLog: EventLog
    private var latestRefresh: Task<Void, Never>?
    private var pendingRefreshes = 0
    private(set) var isRefreshingSelection = false
    private(set) var latestRequestedVersion: Int?
    private var configRevision = 0

    init(configManager: ConfigManager = ConfigManager(), eventLog: EventLog = EventLog()) {
        self.configManager = configManager
        self.eventLog = eventLog
    }
    
    var appliedVersion: Int? {
        _ = configRevision
        return configManager.appliedVersion()
    }
    
    func updateConfig(with debugOptions: DebugOptions) async {
        let config = demoConfig
        let option = debugOptions.configOption
        let version = debugOptions.configVersion
        let latency = debugOptions.latencyMilliseconds
        await configManager.updateConfig(config, option: option, version: version, latencyMilliseconds: latency, log: eventLog)
    }
    
    func startRefresh(with debugOptions: DebugOptions) {
        let config = demoConfig
        let option = debugOptions.configOption
        let version = debugOptions.configVersion
        let latency = debugOptions.latencyMilliseconds
        let previousRefresh = latestRefresh
        latestRequestedVersion = max(latestRequestedVersion ?? version, version)
        pendingRefreshes += 1
        isRefreshingSelection = true
        latestRefresh = Task {
            await previousRefresh?.value
            await configManager.updateConfig(config, option: option, version: version, latencyMilliseconds: latency, log: eventLog)
            pendingRefreshes -= 1
            if pendingRefreshes == 0 {
                isRefreshingSelection = false
                latestRefresh = nil
            }
        }
    }

    func waitForLatestRefresh() async {
        while let task = latestRefresh {
            await task.value
        }
    }

    func resetConfig() {
        guard let config = try? JSONDecoder().decode(Config.self, from: Data(MockConfig.validConfig(version: 1).utf8)),
              configManager.reset(config: config) else { return }
        latestRequestedVersion = nil
        configRevision += 1
    }

    func snapshot() -> Config? {
        configManager.currentConfig()
    }
}
