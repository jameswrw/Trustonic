//
//  File.swift
//  AppCore
//
//  Created by James Weatherley on 01/12/2026.
//

import Foundation

enum Languages: String {
    case en, es
}

struct ConfigApp: Codable {
    let bundleId: String
    let appStoreId: String
    let urlScheme: String
    let isHelpApp: Bool
}

struct ConfigLanguages: Codable {
    let en: ConfigStrings?
    let es: ConfigStrings?
}

struct ConfigStrings: Codable {
    let title: String
    let message: String
    let openApp: String
    let callSupport: String
    let installTitle: String
    let installMessage: String
    let installButton: String?
    let unavailableTitle: String
    let unavailableMessage: String
}

struct ConfigFeatures: Codable {
    let requestHelp: Bool
}

struct Config: Codable {
    let version: Int
    let defaultLanguage: String
    let helpUrl: URL
    let supportPhone: String
    let apps: [ConfigApp]
    let strings: ConfigLanguages
    let features: ConfigFeatures
    
    func validate() -> Bool {
        var valid = validateAppStoreIds()
        if valid {
            valid = validateDefaultLanguage()
        }
        return valid
    }
    
    private func validateAppStoreIds() -> Bool {
        apps
            .map { $0.appStoreId }
            .reduce(true) { partialResult, appStoreId in
                guard partialResult == true else { return false }
                
                var id = Int(appStoreId)
                if id == nil {
                    let prefix = appStoreId.prefix(2)
                    if prefix == "id" {
                        id = Int(appStoreId.dropFirst(2))
                    }
                }
                return id != nil
            }
    }
    
    func validateDefaultLanguage() -> Bool {
        let mirror = Mirror(reflecting: strings)
        return mirror.children.contains { $0.label == defaultLanguage && $0.value as? ConfigStrings != nil }
    }
}
