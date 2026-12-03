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
    public let openPage: String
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
    public let helpUrl: URL?
    public let supportPhone: String?
    public let apps: [ConfigApp]?
    public let strings: ConfigLanguages
    public let features: ConfigFeatures
    
    func validate() -> Bool {
        var valid = validateAppStoreIds()
        if valid {
            valid = validateDefaultLanguage()
        }
        return valid
    }
    
    
    /// Multiple helper apps seems like a misconfiguration, but it's not spelt out in the spec, so allow it.
    /// In the real world this would get flagged up somewhere between design and implementation.
    /// - Returns: true if there is at least one helper app with a valid app store id
    public func validateAppStoreIds() -> Bool {
        guard let apps, apps.count > 0 else { return false }
        
        let validHelperApps = apps
            .filter { $0.isHelpApp }
            .map { $0.appStoreId }
            .filter { appStoreID in
                var idNumber = Int(appStoreID)
                if idNumber == nil && appStoreID.prefix(2) == "id" {
                    idNumber = Int(appStoreID.dropFirst(2))
                }
                return idNumber != nil
            }
        return validHelperApps.count > 0
    }
    
    func validateDefaultLanguage() -> Bool {
        let mirror = Mirror(reflecting: strings)
        return mirror.children.contains { $0.label == defaultLanguage && $0.value as? ConfigStrings != nil }
    }
}
