import Foundation
import Testing
import AppCore
@testable import Trustonic

@MainActor
private final class FakeHelpOpener: HelpOpener {
    var openResult = true
    var storeProductResult = false
    var opened: [URL] = []
    var storeProducts: [String] = []
    var storeDestinations: [String?] = []
    var suspendOpen = false
    var openContinuation: CheckedContinuation<Bool, Never>?
    var suspendStore = false
    var storeContinuation: CheckedContinuation<Bool, Never>?

    func open(_ url: URL) async -> Bool {
        opened.append(url)
        if suspendOpen {
            return await withCheckedContinuation { openContinuation = $0 }
        }
        return openResult
    }

    func openStoreProduct(id: String) async -> Bool {
        storeProducts.append(id)
        if suspendStore {
            return await withCheckedContinuation { storeContinuation = $0 }
        }
        return storeProductResult
    }

    func openAppStore(id: String?) async {
        storeDestinations.append(id)
    }
}

@MainActor
struct RequestHelpActionTests {
    private func model(_ json: String, opener: FakeHelpOpener, log: EventLog? = nil) throws -> RequestHelpViewModel {
        let config = try JSONDecoder().decode(Config.self, from: Data(json.utf8))
        return RequestHelpViewModel(demoConfig: .partnerApp, config: config, preferredLanguages: ["en"], opener: opener, eventLog: log ?? EventLog())
    }

    @Test(arguments: [
        #"{"features":{"requestHelp":true},"strings":{"en":{}},"apps":[{"bundleId":"com.example.app","urlScheme":"partner://","isHelpApp":true}]}"#,
        #"{"features":{"requestHelp":true},"strings":{"en":{}},"supportPhone":"123"}"#
    ])
    func repeatedTapsDuringExternalOpenAreIgnored(json: String) async throws {
        let opener = FakeHelpOpener()
        opener.suspendOpen = true
        let log = EventLog()
        let model = try model(json, opener: opener, log: log)
        let first = Task { await model.performAction() }
        while opener.openContinuation == nil { await Task.yield() }
        await model.performAction()
        #expect(opener.opened.count == 1)
        #expect(log.events.map(\.outcome) == [.tapIgnored])
        opener.openContinuation?.resume(returning: true)
        await first.value
    }

    @Test func repeatedPageTapsAreIgnoredUntilDismissed() async throws {
        let log = EventLog()
        let model = try model(#"{"features":{"requestHelp":true},"strings":{"en":{}},"helpUrl":"https://example.com"}"#, opener: FakeHelpOpener(), log: log)
        await model.performAction()
        await model.performAction()
        #expect(log.events.map(\.outcome) == [.openHelpURL, .tapIgnored])
        model.presentation = nil
        model.presentationDidDismiss()
        await model.performAction()
        if case .page = model.presentation {} else { Issue.record("Expected page to reopen") }
        #expect(log.events.map(\.outcome) == [.openHelpURL, .tapIgnored, .openHelpURL])
    }

    @Test func repeatedInstallTapsAreIgnored() async throws {
        let opener = FakeHelpOpener()
        opener.suspendStore = true
        let log = EventLog()
        let model = try model(#"{"features":{"requestHelp":true},"strings":{"en":{}},"apps":[{"bundleId":"com.example.app","appStoreId":"id123","isHelpApp":true}]}"#, opener: opener, log: log)
        await model.performAction()
        guard case .install(let app) = model.presentation else {
            Issue.record("Expected install sheet")
            return
        }
        await model.performAction()
        let first = Task { await model.install(app) }
        while opener.storeContinuation == nil { await Task.yield() }
        await model.install(app)
        #expect(opener.storeProducts == ["id123"])
        #expect(log.events.map(\.outcome) == [.tapIgnored, .tapIgnored])
        opener.storeContinuation?.resume(returning: false)
        await first.value
        #expect(opener.storeDestinations == ["id123"])
    }

    @Test func installedAppOpensWithoutPresentingInstall() async throws {
        let opener = FakeHelpOpener()
        let model = try model(#"{"features":{"requestHelp":true},"strings":{"en":{}},"helpUrl":"https://example.com","apps":[{"bundleId":"com.example.app","urlScheme":"partner://","isHelpApp":true}]}"#, opener: opener)
        await model.performAction()
        #expect(opener.opened.map(\.absoluteString) == ["partner://"])
        #expect(model.presentation == nil)
        #expect(opener.storeDestinations.isEmpty)
    }

    @Test func missingAppShowsInstallAndStoreFailureOpensExternalStore() async throws {
        let opener = FakeHelpOpener()
        opener.openResult = false
        let model = try model(#"{"features":{"requestHelp":true},"strings":{"en":{}},"apps":[{"bundleId":"com.example.app","urlScheme":"partner://","appStoreId":"id123","isHelpApp":true}]}"#, opener: opener)
        await model.performAction()
        #expect(opener.opened.map(\.absoluteString) == ["partner://"])
        guard case .install(let app) = model.presentation else {
            Issue.record("Expected install sheet")
            return
        }
        await model.install(app)
        #expect(opener.storeProducts == ["id123"])
        #expect(opener.storeDestinations == ["id123"])
        #expect(model.presentation == nil)
    }

    @Test func invalidStoreIDOpensStoreHome() async throws {
        let opener = FakeHelpOpener()
        let model = try model(#"{"features":{"requestHelp":true},"strings":{"en":{}},"apps":[{"bundleId":"com.example.app","appStoreId":"bad","isHelpApp":true}]}"#, opener: opener)
        await model.performAction()
        guard case .install(let app) = model.presentation else {
            Issue.record("Expected install sheet")
            return
        }
        await model.install(app)
        #expect(opener.storeProducts.isEmpty)
        #expect(opener.storeDestinations.count == 1)
        #expect(opener.storeDestinations[0] == nil)
    }

    @Test func pageIsPresentedAndPhoneOpensDialer() async throws {
        let opener = FakeHelpOpener()
        let page = try model(#"{"features":{"requestHelp":true},"strings":{"en":{}},"helpUrl":"https://example.com/help"}"#, opener: opener)
        await page.performAction()
        if case .page(let url) = page.presentation {
            #expect(url.host == "example.com")
        } else {
            Issue.record("Expected help page")
        }
        #expect(opener.opened.isEmpty)
        let phone = try model(#"{"features":{"requestHelp":true},"strings":{"en":{}},"supportPhone":"+1-555-0100"}"#, opener: opener)
        await phone.performAction()
        #expect(opener.opened.map(\.absoluteString) == ["tel:+15550100"])
    }

    @Test func unavailableAndNoActionScreensHaveNoButton() throws {
        let opener = FakeHelpOpener()
        let disabled = try model(#"{"features":{"requestHelp":false},"strings":{"en":{"unavailableTitle":"Unavailable","unavailableMessage":"Please try again","openPage":"Open page"}},"helpUrl":"https://example.com"}"#, opener: opener)
        #expect(disabled.requestHelpTitle() == "Unavailable")
        #expect(disabled.requestHelpMessage() == "Please try again")
        #expect(disabled.ctaText() == nil)

        let noAction = try model(#"{"features":{"requestHelp":true},"strings":{"en":{"title":"Request help","message":"Choose help"}}}"#, opener: opener)
        #expect(noAction.requestHelpTitle() == "Request help")
        #expect(noAction.requestHelpMessage() == "Choose help")
        #expect(noAction.ctaText() == nil)
    }

    @Test func missingButtonLabelsUseDefaultsForSelectedActions() throws {
        let opener = FakeHelpOpener()
        let app = try model(#"{"features":{"requestHelp":true},"strings":{"en":{}},"apps":[{"bundleId":"com.example.app","isHelpApp":true}]}"#, opener: opener)
        let page = try model(#"{"features":{"requestHelp":true},"strings":{"en":{"openPage":"  "}},"helpUrl":"https://example.com"}"#, opener: opener)
        let phone = try model(#"{"features":{"requestHelp":true},"strings":{"en":{"callSupport":"null"}},"supportPhone":"123"}"#, opener: opener)
        #expect(app.ctaText() == "Open partner app")
        #expect(app.installButtonText() == "Install app")
        #expect(page.ctaText() == "Open help page")
        #expect(phone.ctaText() == "Call support")

        let configured = try model(#"{"features":{"requestHelp":true},"strings":{"en":{"openApp":"Contact partner","installButton":"Get partner"}},"apps":[{"bundleId":"com.example.app","isHelpApp":true}]}"#, opener: opener)
        #expect(configured.ctaText() == "Contact partner")
        #expect(configured.installButtonText() == "Get partner")

        let noAction = try model(MockConfig.noAction.patchedVersion(7), opener: opener)
        #expect(noAction.ctaText() == nil)
    }

    @Test func successfulInAppStoreDoesNotOpenExternalStore() async throws {
        let opener = FakeHelpOpener()
        opener.storeProductResult = true
        let model = try model(#"{"features":{"requestHelp":true},"strings":{"en":{}},"apps":[{"bundleId":"com.example.app","appStoreId":"123","isHelpApp":true}]}"#, opener: opener)
        await model.performAction()
        guard case .install(let app) = model.presentation else {
            Issue.record("Expected install sheet")
            return
        }
        await model.install(app)
        #expect(opener.storeProducts == ["123"])
        #expect(opener.storeDestinations.isEmpty)
    }
}
