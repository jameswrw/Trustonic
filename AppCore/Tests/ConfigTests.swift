import Foundation
import Testing
@testable import AppCore

struct ConfigTests {
    private func decode(_ json: String) throws -> Config {
        try JSONDecoder().decode(Config.self, from: Data(json.utf8))
    }

    @Test func missingFieldsUseSafeDefaultsAndUnknownFieldsAreIgnored() throws {
        let config = try decode("""
        {"strings":{"en":{}},"unknown":{"anything":true}}
        """)
        #expect(config.validate())
        #expect(config.version == 0)
        #expect(config.defaultLanguage == "en")
        #expect(config.apps.isEmpty)
        #expect(config.helpUrl == nil)
        #expect(config.supportPhone == nil)
        #expect(!config.features.requestHelp)
        #expect(config.strings.en?.title == nil)
    }

    @Test(arguments: ["", " ", "null", " NULL "])
    func blankAndNullStringsAreMissing(_ value: String) throws {
        let json = try JSONSerialization.data(withJSONObject: [
            "defaultLanguage": value, "helpUrl": value, "supportPhone": value,
            "apps": [["bundleId": value, "appStoreId": value, "urlScheme": value, "isHelpApp": true]],
            "strings": ["en": ["title": value]]
        ])
        let config = try JSONDecoder().decode(Config.self, from: json)
        #expect(config.validate())
        #expect(config.defaultLanguage == "en")
        #expect(config.helpUrl == nil)
        #expect(config.supportPhone == nil)
        #expect(config.apps[0].bundleId == nil)
        #expect(config.apps[0].appStoreId == nil)
        #expect(config.apps[0].urlScheme == nil)
        #expect(config.strings.en?.title == nil)
    }

    @Test(arguments: [
        ("12345", "12345"), ("id12345", "id12345"),
        ("123456789012345678901234567890", "123456789012345678901234567890"),
        ("id", nil), ("+123", nil), ("-123", nil), ("id12a", nil),
        ("１２３", nil), ("null", nil), ("", nil)
    ] as [(String, String?)])
    func appStoreIdIsOptionalAndRequiresASCIIDigits(input: String, expected: String?) throws {
        let app = ConfigApp(bundleId: "com.example.partner", appStoreId: input, urlScheme: nil, isHelpApp: true)
        #expect(app.appStoreId == expected)
    }

    @Test(arguments: [
        ("https://example.com/help", true), ("HTTPS://example.com/help", true),
        ("http://example.com", false), ("ftp://example.com", false),
        ("https:///help", false), ("example.com", false), ("null", false), ("", false)
    ])
    func onlyHTTPSURLsWithHostsAreAccepted(input: String, accepted: Bool) throws {
        let data = try JSONSerialization.data(withJSONObject: [
            "helpUrl": input, "strings": ["en": [:]]
        ])
        let config = try JSONDecoder().decode(Config.self, from: data)
        #expect(config.validate())
        #expect((config.helpUrl != nil) == accepted)
    }

    @Test func optionalDestinationsDoNotDetermineConfigValidity() throws {
        for json in [
            #"{"strings":{"en":{}},"supportPhone":"123"}"#,
            #"{"strings":{"en":{}},"helpUrl":"https://example.com"}"#,
            #"{"strings":{"en":{}}}"#,
            #"{"strings":{"en":{}},"apps":[{"bundleId":"com.example.app","appStoreId":"bad","isHelpApp":true}]}"#
        ] {
            #expect(try decode(json).validate())
        }
    }

    @Test func defaultLanguageMustExistAndArbitraryLanguagesAreSupported() throws {
        #expect(try decode(#"{"defaultLanguage":"fr","strings":{"fr":{"title":"Bonjour"}}}"#).validate())
        #expect(try !decode(#"{"defaultLanguage":"fr","strings":{"en":{}}}"#).validate())
        #expect(try !decode(#"{}"#).validate())
        #expect(try !decode(#"{"strings":{"en":null}}"#).validate())
    }

    @Test func missingAppFieldsHaveSafeDefaults() throws {
        let config = try decode(#"{"strings":{"en":{}},"apps":[{}]}"#)
        let app = try #require(config.apps.first)
        #expect(app.bundleId == nil)
        #expect(app.appStoreId == nil)
        #expect(app.urlScheme == nil)
        #expect(!app.isHelpApp)
    }

    @Test func invalidDefaultLanguageCannotReplaceSavedConfig() throws {
        var saved: Data?
        let manager = ConfigManager(loadData: { saved }, saveData: { saved = $0 })
        let good = try decode(#"{"version":7,"strings":{"en":{}}}"#)
        let invalid = try decode(#"{"version":8,"defaultLanguage":"fr","strings":{"en":{}}}"#)
        #expect(manager.store(config: good))
        #expect(!manager.store(config: invalid))
        #expect(manager.appliedVersion() == 7)
    }

    @Test func encodedConfigRoundTripsValidationAndValues() throws {
        let config = try decode(#"{"version":2,"strings":{"fr":{"title":"Bonjour"}},"defaultLanguage":"fr","helpUrl":"https://example.com","apps":[{"bundleId":"com.example.app","appStoreId":"id123","isHelpApp":true}]}"#)
        let restored = try JSONDecoder().decode(Config.self, from: JSONEncoder().encode(config))
        #expect(restored.validate())
        #expect(restored.strings.values["fr"]?.title == "Bonjour")
        #expect(restored.apps.first?.appStoreId == "id123")
        #expect(restored.helpUrl?.host == "example.com")
    }
}
