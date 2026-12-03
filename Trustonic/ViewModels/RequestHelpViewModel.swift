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
    
    func isHelpAvailable() -> Bool {
        config?.features.requestHelp ?? false
    }
    
    func requestHelpTitle() -> String? {
        if let requestHelp = config?.features.requestHelp, requestHelp {
            config?.strings.en?.title
        } else {
            config?.strings.en?.unavailableTitle
        }
    }
    
    func requestHelpMessage() -> String? {
        if let requestHelp = config?.features.requestHelp, requestHelp {
            config?.strings.en?.message
        } else {
            config?.strings.en?.unavailableMessage
        }
    }
    
    func ctaText() -> String? {
        var text: String? = nil
        
        if let config {
            if config.validateAppStoreIds() {
                text = config.strings.en?.openApp
            } else if config.helpUrl != nil {
                text = config.strings.en?.openPage
            } else if config.supportPhone != nil {
                text = config.strings.en?.callSupport
            }
        }
        return text
    }
}

