import Foundation

private func present(_ value: String?) -> String? {
    guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines),
          !value.isEmpty, value.lowercased() != "null" else { return nil }
    return value
}

public struct ConfigApp: Codable {
    public let bundleId: String?
    public let appStoreId: String?
    public let urlScheme: String?
    public let isHelpApp: Bool

    public init(bundleId: String?, appStoreId: String?, urlScheme: String?, isHelpApp: Bool) {
        self.bundleId = present(bundleId)
        let id = present(appStoreId)
        let digits = id.map { $0.hasPrefix("id") ? String($0.dropFirst(2)) : $0 }
        self.appStoreId = digits.flatMap {
            let digits = CharacterSet(charactersIn: "0123456789")
            return !$0.isEmpty && $0.unicodeScalars.allSatisfy { digits.contains($0) } ? id : nil
        }
        self.urlScheme = present(urlScheme)
        self.isHelpApp = isHelpApp
    }

    private enum CodingKeys: String, CodingKey { case bundleId, appStoreId, urlScheme, isHelpApp }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            bundleId: try values.decodeIfPresent(String.self, forKey: .bundleId),
            appStoreId: try values.decodeIfPresent(String.self, forKey: .appStoreId),
            urlScheme: try values.decodeIfPresent(String.self, forKey: .urlScheme),
            isHelpApp: try values.decodeIfPresent(Bool.self, forKey: .isHelpApp) ?? false
        )
    }
}

public struct ConfigLanguages: Codable {
    public let values: [String: ConfigStrings]
    public var en: ConfigStrings? { values["en"] }
    public var es: ConfigStrings? { values["es"] }

    public init(values: [String: ConfigStrings]) {
        self.values = values
    }

    private struct LanguageKey: CodingKey {
        let stringValue: String
        let intValue: Int? = nil

        init?(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { return nil }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: LanguageKey.self)
        var languages: [String: ConfigStrings] = [:]
        for key in container.allKeys {
            languages[key.stringValue] = try container.decodeIfPresent(ConfigStrings.self, forKey: key)
        }
        values = languages
    }

    public func encode(to encoder: Encoder) throws {
        try values.encode(to: encoder)
    }
}

public struct ConfigStrings: Codable {
    public let title: String?
    public let message: String?
    public let openApp: String?
    public let openPage: String?
    public let callSupport: String?
    public let installTitle: String?
    public let installMessage: String?
    public let installButton: String?
    public let unavailableTitle: String?
    public let unavailableMessage: String?

    private enum CodingKeys: String, CodingKey {
        case title, message, openApp, openPage, callSupport, installTitle, installMessage
        case installButton, unavailableTitle, unavailableMessage
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        title = present(try values.decodeIfPresent(String.self, forKey: .title))
        message = present(try values.decodeIfPresent(String.self, forKey: .message))
        openApp = present(try values.decodeIfPresent(String.self, forKey: .openApp))
        openPage = present(try values.decodeIfPresent(String.self, forKey: .openPage))
        callSupport = present(try values.decodeIfPresent(String.self, forKey: .callSupport))
        installTitle = present(try values.decodeIfPresent(String.self, forKey: .installTitle))
        installMessage = present(try values.decodeIfPresent(String.self, forKey: .installMessage))
        installButton = present(try values.decodeIfPresent(String.self, forKey: .installButton))
        unavailableTitle = present(try values.decodeIfPresent(String.self, forKey: .unavailableTitle))
        unavailableMessage = present(try values.decodeIfPresent(String.self, forKey: .unavailableMessage))
    }
}

public struct ConfigFeatures: Codable {
    public let requestHelp: Bool

    private enum CodingKeys: String, CodingKey { case requestHelp }

    public init(requestHelp: Bool = false) {
        self.requestHelp = requestHelp
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        requestHelp = try values.decodeIfPresent(Bool.self, forKey: .requestHelp) ?? false
    }
}

public struct Config: Codable {
    public let version: Int
    public let defaultLanguage: String
    public let helpUrl: URL?
    public let supportPhone: String?
    public let apps: [ConfigApp]
    public let strings: ConfigLanguages
    public let features: ConfigFeatures

    private enum CodingKeys: String, CodingKey {
        case version, defaultLanguage, helpUrl, supportPhone, apps, strings, features
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        version = try values.decodeIfPresent(Int.self, forKey: .version) ?? 0
        defaultLanguage = present(try values.decodeIfPresent(String.self, forKey: .defaultLanguage)) ?? "en"
        let rawURL = present(try values.decodeIfPresent(String.self, forKey: .helpUrl))
        if let rawURL, let url = URL(string: rawURL),
           url.scheme?.lowercased() == "https", let host = url.host, !host.isEmpty {
            helpUrl = url
        } else {
            helpUrl = nil
        }
        supportPhone = present(try values.decodeIfPresent(String.self, forKey: .supportPhone))
        apps = try values.decodeIfPresent([ConfigApp].self, forKey: .apps) ?? []
        strings = try values.decodeIfPresent(ConfigLanguages.self, forKey: .strings) ?? ConfigLanguages(values: [:])
        features = try values.decodeIfPresent(ConfigFeatures.self, forKey: .features)
            ?? ConfigFeatures()
    }

    public func validate() -> Bool {
        strings.values[defaultLanguage] != nil
    }

    /// Kept for the current screen until action selection moves into the domain layer.
    public func validateAppStoreIds() -> Bool {
        apps.contains { $0.isHelpApp && $0.bundleId != nil }
    }
}
