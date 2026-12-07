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

@MainActor
@Observable
class RequestHelpViewModel {
    let demoConfig: DemoConfig
    let config: Config?
    private let preferredLanguages: [String]
    private let opener: any HelpOpener
    private let eventLog: EventLog
    private var isOpening = false
    private var isInstalling = false
    private var isPresenting = false
    var presentation: HelpPresentation?

    init(
        demoConfig: DemoConfig,
        config: Config? = nil,
        preferredLanguages: [String] = Locale.preferredLanguages,
        opener: (any HelpOpener)? = nil,
        eventLog: EventLog = EventLog()
    ) {
        self.demoConfig = demoConfig
        self.config = config
        self.preferredLanguages = preferredLanguages
        self.opener = opener ?? SystemHelpOpener(eventLog: eventLog)
        self.eventLog = eventLog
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
        case .app: text(.openApp) ?? "Open partner app"
        case .page: text(.openPage) ?? "Open help page"
        case .phone: text(.callSupport) ?? "Call support"
        case nil: nil
        }
    }

    func installButtonText() -> String {
        text(.installButton) ?? "Install app"
    }

    func performAction() async {
        guard !isOpening, !isInstalling, !isPresenting, presentation == nil else {
            eventLog.record(.tapIgnored)
            return
        }
        guard action != nil else { return }
        isOpening = true
        defer { isOpening = false }
        switch action {
        case .app(let app):
            guard let scheme = app.urlScheme, let url = URL(string: scheme), url.scheme != nil else {
                isPresenting = true
                presentation = .install(app)
                return
            }
            if !(await opener.open(url)) {
                isPresenting = true
                presentation = .install(app)
            } else {
                await allowOpeningTransition()
            }
        case .page(let url):
            eventLog.record(.openHelpURL)
            isPresenting = true
            presentation = .page(url)
        case .phone(let phone):
            let allowed = CharacterSet(charactersIn: "+0123456789")
            let number = String(phone.unicodeScalars.filter { allowed.contains($0) })
            guard !number.isEmpty, let url = URL(string: "tel:\(number)") else { return }
            _ = await opener.open(url)
            await allowOpeningTransition()
        case nil:
            break
        }
    }

    func install(_ app: ConfigApp) async {
        guard !isInstalling else {
            eventLog.record(.tapIgnored)
            return
        }
        isInstalling = true
        defer {
            isInstalling = false
        }
        presentation = nil
        if let id = app.appStoreId, await opener.openStoreProduct(id: id) {
            await allowOpeningTransition()
            return
        }
        await opener.openAppStore(id: app.appStoreId)
        await allowOpeningTransition()
    }

    func presentationDidDismiss() {
        isPresenting = false
    }

    private func allowOpeningTransition() async {
        // Keep the guard briefly after the system reports success so rapid taps
        // cannot start a second open while the app switch is still animating.
        try? await Task.sleep(for: .milliseconds(500))
    }

    func text(_ key: HelpString) -> String? {
        config?.helpText(key, preferredLanguages: preferredLanguages)
    }
}
