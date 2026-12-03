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
    let configManager = ConfigManager()
    let eventLog = EventLog()
    
    var appliedVersion: Int? {
        configManager.appliedVersion()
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
        Task {
            await configManager.updateConfig(config, option: option, version: version, latencyMilliseconds: latency, log: eventLog)
        }
    }

    func snapshot() -> Config? {
        configManager.currentConfig()
    }
}
