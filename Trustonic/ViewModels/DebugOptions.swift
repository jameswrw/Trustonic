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
    var networkLatency: Double // milliseconds
    var configVersion: Int
    
    init(debugOption: ConfigOption = .valid, networkLatency: Double = 500, configVersion: Int = 7) {
        self.configOption = debugOption
        self.networkLatency = networkLatency
        self .configVersion = configVersion
    }
}
