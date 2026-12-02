//
//  DemoViewModel.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import Observation

@Observable
class DemoViewModel {
    
    var appliedVersion: Int? {
        ConfigManager().appliedVersion()
    }
    
    var demoConfig: DemoConfig = .partnerApp
}
