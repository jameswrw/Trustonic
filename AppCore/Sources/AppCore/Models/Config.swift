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

public struct ConfigApp: Codable {
    public let bundleId: String
    public let appStoreId: String
    public let urlScheme: String
    public let isHelpApp: Bool
}

public struct ConfigLanguages: Codable {
    public let en: ConfigStrings?
    public let es: ConfigStrings?
}

public struct ConfigStrings: Codable {
    public let title: String
    public let message: String
    public let openApp: String
    public let callSupport: String
    public let installTitle: String
    public let installMessage: String
    public let installButton: String?
    public let unavailableTitle: String
    public let unavailableMessage: String
}

public struct ConfigFeatures: Codable {
    public let requestHelp: Bool
}

public struct Config: Codable {
    public let version: Int
    public let defaultLanguage: String
    public let helpUrl: URL
    public let supportPhone: String
    public let apps: [ConfigApp]
    public let strings: ConfigLanguages
    public let features: ConfigFeatures
    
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
