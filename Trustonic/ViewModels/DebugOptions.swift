//
//  DebugOptions.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import Observation

@Observable
class DebugOptions {
    var configOption: ConfigOption
    var simulateAppInstalled = false
    var networkSpeed: Double

    var latencyMilliseconds: Int {
        Int((2_100 - min(max(networkSpeed, 100), 2_000)).rounded())
    }
    var configVersion: Int
    
    init(debugOption: ConfigOption = .valid, networkSpeed: Double = 500, configVersion: Int = 7) {
        self.configOption = debugOption
        self.networkSpeed = networkSpeed
        self.configVersion = configVersion
    }
}
