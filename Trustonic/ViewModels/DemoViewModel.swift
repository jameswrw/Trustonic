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
        await configManager.updateConfig(toVersion: debugOptions.configVersion, log: eventLog)
    }
    
    func download(config: DemoConfig) async -> Config? {
        await configManager.download(config: config)
    }
}
