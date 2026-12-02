//
//  DebugMenuViewModel.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import Observation

@Observable
class DebugMenuViewModel {
    var debugOption: DebugOption
    var networkLatency: Double // milliseconds
    var configVersion: Int
    
    init(debugOption: DebugOption = .valid, networkLatency: Double = 500, configVersion: Int = 7) {
        self.debugOption = debugOption
        self.networkLatency = networkLatency
        self .configVersion = configVersion
    }
}
