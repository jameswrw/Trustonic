//
//  RequestHelpViewModel.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import Observation

@Observable
class RequestHelpViewModel {
    var demoConfig: DemoConfig
    
    init(demoConfig: DemoConfig) {
        self.demoConfig = demoConfig
    }
}

