//
//  RequestHelpViewModel.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import Observation
import AppCore

@Observable
class RequestHelpViewModel {
    var demoConfig: DemoConfig
    var config: Config?
    
    init(demoConfig: DemoConfig) {
        self.demoConfig = demoConfig
    }
}

