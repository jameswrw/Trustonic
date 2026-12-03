//
//  ConfigTests.swift
//  AppCore
//
//  Created by James Weatherley on 02/12/2026.
//

import Testing
import Foundation
@testable import AppCore

struct ConfigTests {

    let validHelperApp = ConfigApp(
        bundleId: "net.weatherley",
        appStoreId: "id12345",
        urlScheme: "foobar://",
        isHelpApp: true
    )
    
    let invalidHelperApp = ConfigApp(
        bundleId: "net.weatherley",
        appStoreId: "invalid12345",
        urlScheme: "foobar://",
        isHelpApp: true
    )
    
    let nonHelperApp = ConfigApp(
        bundleId: "net.weatherley",
        appStoreId: "invalid12345",
        urlScheme: "foobar://",
        isHelpApp: false
    )
    
    let strings = ConfigStrings(
        title: "Title",
        message: "Hello",
        openApp: "Open App",
        openPage: "Open URL",
        callSupport: "Call Support",
        installTitle: "Install Title",
        installMessage: "Install Message",
        installButton: "Tap Me",
        unavailableTitle: "Unavailable",
        unavailableMessage: "Not Here"
    )
    
    @Test func `config with valid helper app and default language validates`() async throws {
        let config = buildConfig(withApps: [validHelperApp, nonHelperApp], strings: strings)
        #expect(config.validate())
    }
    
    @Test func `config with invalid helper app and default language does not validate`() async throws {
        let config = buildConfig(withApps: [invalidHelperApp, nonHelperApp], strings: strings)
        #expect(!config.validate())
    }
    
    @Test func `config with no helper app and default language does not validate`() async throws {
        let config = buildConfig(withApps: [invalidHelperApp], strings: strings)
        #expect(!config.validate())
    }
    
    @Test func `config with no apps at all and default language does not validate`() async throws {
        let config = buildConfig(withApps: [], strings: strings)
        #expect(!config.validate())
    }
    
    @Test func `config with valid helper app and no default language definitions does not validate`() async throws {
        let config = buildConfig(withApps: [validHelperApp, nonHelperApp], strings: nil)
        #expect(!config.validate())
    }
    
    @Test(arguments: [
        (nil, true), ("12345", true), ("id12345", true),
        ("123456789012345678901234567890", true),
        ("", false), ("id", false), ("+123", false), ("-123", false),
        ("id12a", false), (" 123", false), ("１２３", false)
    ] as [(String?, Bool)])
    func appStoreIdValidation(appStoreId: String?, expected: Bool) {
        let app = ConfigApp(
            bundleId: "net.weatherley",
            appStoreId: appStoreId,
            urlScheme: "foobar://",
            isHelpApp: true
        )
        let config = buildConfig(withApps: [app], strings: strings)
        #expect(config.validateAppStoreIds() == expected)
    }

    @Test func helperAppValidationRequiresAtLeastOneValidHelper() {
        #expect(!buildConfig(withApps: [nonHelperApp], strings: strings).validateAppStoreIds())
        #expect(buildConfig(withApps: [invalidHelperApp, validHelperApp], strings: strings).validateAppStoreIds())
    }

    func buildConfig(withApps apps: [ConfigApp], strings englishStrings: ConfigStrings?) -> Config {
        Config(
            version: 7,
            defaultLanguage: "en",
            helpUrl: URL(string: "https://example.com"),
            supportPhone: "01-811-8055",
            apps: apps,
            strings: ConfigLanguages(
                en: englishStrings,
                es: nil
            ),
            features: ConfigFeatures(
                requestHelp: true
            )
        )
    }

}
