//
//  DebugOption.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

enum ConfigOption: String, CaseIterable, Identifiable {
    case valid = "Valid config"
    case invalidJSON = "Config is invalid JSON"
    case invalidLanguage = "Config default language has no strings"
    
    var id: Self { self }
}
