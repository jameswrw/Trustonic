//
//  EventLog.swift
//  Trustonic
//
//  Created by James Weatherley on 06/12/2026.
//

import Foundation
import AppCore

extension EventLog {
    func eventDescription(_ outcome: LogEvent.Event) -> String {
        switch outcome {
        case .refreshApplied(let version):
            "v\(version) applied"
        case .refreshIgnored(let version):
            "v\(version) ignored, not newer"
        case .refreshRejected(let reason):
            switch reason {
            case .invalidJSON: "Refresh rejected: invalid JSON"
            case .missingDefaultLanguage: "Refresh rejected: default language has no strings"
            case .invalidConfig: "Refresh rejected: invalid config"
            case .requestFailed: "Refresh rejected: request failed"
            }
        case .tapIgnored:
            "Tap ignored, already opening"
        case .appStoreLink:
            "Opening helper app app store link"
        case .appStore:
            "Opening app store"
        case .phone:
            "Dial help number"
        case .openInstalledApp:
            "Opening helper app"
        case .openHelpURL:
            "Opening help page"
        }
    }
}
