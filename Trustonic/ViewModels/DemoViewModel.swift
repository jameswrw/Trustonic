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
        await configManager.updateConfig(demoConfig, toVersion: debugOptions.configVersion, log: eventLog)
    }
    
    func snapshot() -> Config? {
        configManager.currentConfig()
    }
}
