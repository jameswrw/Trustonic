import Foundation
import Testing
import AppCore
@testable import Trustonic

@MainActor
private final class FakeHelpOpener: HelpOpener {
    var installed = false
    var openResult = true
    var storeProductResult = false
    var opened: [URL] = []
    var storeProducts: [String] = []
    var storeDestinations: [String?] = []

    func isAppInstalled(scheme: URL) -> Bool { installed }

    func open(_ url: URL) async -> Bool {
        opened.append(url)
        return openResult
    }

    func openStoreProduct(id: String) async -> Bool {
        storeProducts.append(id)
        return storeProductResult
    }

    func openAppStore(id: String?) async {
        storeDestinations.append(id)
    }
}

@MainActor
struct RequestHelpActionTests {
    private func model(_ json: String, opener: FakeHelpOpener) throws -> RequestHelpViewModel {
        let model = RequestHelpViewModel(demoConfig: .partnerApp, preferredLanguages: ["en"], opener: opener)
        model.config = try JSONDecoder().decode(Config.self, from: Data(json.utf8))
        return model
    }

    @Test func installedAppOpensAndFailureDoesNotOpenAnotherAction() async throws {
        let opener = FakeHelpOpener()
        opener.installed = true
        opener.openResult = false
        let model = try model(#"{"features":{"requestHelp":true},"strings":{"en":{}},"helpUrl":"https://example.com","apps":[{"bundleId":"com.example.app","urlScheme":"partner://","isHelpApp":true}]}"#, opener: opener)
        await model.performAction()
        #expect(opener.opened.map(\.absoluteString) == ["partner://"])
        #expect(model.presentation == nil)
        #expect(opener.storeDestinations.isEmpty)
    }

    @Test func missingAppShowsInstallAndStoreFailureOpensExternalStore() async throws {
        let opener = FakeHelpOpener()
        let model = try model(#"{"features":{"requestHelp":true},"strings":{"en":{}},"apps":[{"bundleId":"com.example.app","urlScheme":"partner://","appStoreId":"id123","isHelpApp":true}]}"#, opener: opener)
        await model.performAction()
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
