import Foundation
import Observation
import AppCore

enum HelpPresentation: Identifiable {
    case page(URL)
    case install(ConfigApp)

    var id: String {
        switch self {
        case .page: "page"
        case .install: "install"
        }
    }
}

@Observable
class RequestHelpViewModel {
    let demoConfig: DemoConfig
    let config: Config?
    private let preferredLanguages: [String]
    private let opener: any HelpOpener
    var presentation: HelpPresentation?

    init(
        demoConfig: DemoConfig,
        config: Config? = nil,
        preferredLanguages: [String] = Locale.preferredLanguages,
        opener: any HelpOpener = SystemHelpOpener()
    ) {
        self.demoConfig = demoConfig
        self.config = config
        self.preferredLanguages = preferredLanguages
        self.opener = opener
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

    func performAction() async {
        switch action {
        case .app(let app):
            guard let scheme = app.urlScheme, let url = URL(string: scheme), url.scheme != nil else {
                presentation = .install(app)
                return
            }
            if opener.isAppInstalled(scheme: url) {
                _ = await opener.open(url)
            } else {
                presentation = .install(app)
            }
        case .page(let url):
            presentation = .page(url)
        case .phone(let phone):
            let allowed = CharacterSet(charactersIn: "+0123456789")
            let number = String(phone.unicodeScalars.filter { allowed.contains($0) })
            guard !number.isEmpty, let url = URL(string: "tel:\(number)") else { return }
            _ = await opener.open(url)
        case nil:
            break
        }
    }

    func install(_ app: ConfigApp) async {
        presentation = nil
        if let id = app.appStoreId, await opener.openStoreProduct(id: id) {
            return
        }
        await opener.openAppStore(id: app.appStoreId)
    }

    func text(_ key: HelpString) -> String? {
        config?.helpText(key, preferredLanguages: preferredLanguages)
    }
}
