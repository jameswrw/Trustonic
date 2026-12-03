import Foundation
import Observation
import AppCore

@Observable
class RequestHelpViewModel {
    let demoConfig: DemoConfig
    var config: Config?
    private let preferredLanguages: [String]

    init(demoConfig: DemoConfig, preferredLanguages: [String] = Locale.preferredLanguages) {
        self.demoConfig = demoConfig
        self.preferredLanguages = preferredLanguages
    }

    var action: HelpAction? { config?.helpAction }

    func isHelpAvailable() -> Bool {
        config?.features.requestHelp ?? false
    }

    func requestHelpTitle() -> String? {
        text(isHelpAvailable() ? .title : .unavailableTitle)
    }

    func requestHelpMessage() -> String? {
        text(isHelpAvailable() ? .message : .unavailableMessage)
    }

    func ctaText() -> String? {
        switch action {
        case .app: text(.openApp)
        case .page: text(.openPage)
        case .phone: text(.callSupport)
        case nil: nil
        }
    }

    func text(_ key: HelpString) -> String? {
        config?.helpText(key, preferredLanguages: preferredLanguages)
    }
}
