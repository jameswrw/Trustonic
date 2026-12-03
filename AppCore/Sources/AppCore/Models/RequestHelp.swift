import Foundation

public enum HelpAction {
    case app(ConfigApp)
    case page(URL)
    case phone(String)
}

public enum HelpString {
    case title, message, openApp, openPage, callSupport
    case installTitle, installMessage, installButton, unavailableTitle, unavailableMessage

    fileprivate func value(in strings: ConfigStrings) -> String? {
        switch self {
        case .title: strings.title
        case .message: strings.message
        case .openApp: strings.openApp
        case .openPage: strings.openPage
        case .callSupport: strings.callSupport
        case .installTitle: strings.installTitle
        case .installMessage: strings.installMessage
        case .installButton: strings.installButton
        case .unavailableTitle: strings.unavailableTitle
        case .unavailableMessage: strings.unavailableMessage
        }
    }
}

public extension Config {
    var helpAction: HelpAction? {
        guard features.requestHelp else { return nil }
        if let app = apps.first(where: { $0.isHelpApp && $0.hasValidBundleId }) {
            return .app(app)
        }
        if let helpUrl { return .page(helpUrl) }
        if let supportPhone { return .phone(supportPhone) }
        return nil
    }

    func helpText(_ key: HelpString, preferredLanguages: [String]) -> String? {
        let languages = strings.values
        let normalized = Dictionary(languages.keys.map {
            ($0.replacingOccurrences(of: "_", with: "-").lowercased(), $0)
        }, uniquingKeysWith: { first, _ in first })

        var selected: ConfigStrings?
        for language in preferredLanguages {
            var candidate = language.replacingOccurrences(of: "_", with: "-").lowercased()
            while !candidate.isEmpty {
                if let key = normalized[candidate] {
                    selected = languages[key]
                    break
                }
                guard let separator = candidate.lastIndex(of: "-") else { break }
                candidate = String(candidate[..<separator])
            }
            if selected != nil { break }
        }
        return selected.flatMap { key.value(in: $0) }
            ?? languages[defaultLanguage].flatMap { key.value(in: $0) }
    }
}

private extension ConfigApp {
    var hasValidBundleId: Bool {
        guard let bundleId else { return false }
        let components = bundleId.split(separator: ".", omittingEmptySubsequences: false)
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-")
        return components.count >= 2 && components.allSatisfy {
            !$0.isEmpty && $0.unicodeScalars.allSatisfy { allowed.contains($0) }
        }
    }
}
