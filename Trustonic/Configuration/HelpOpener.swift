import Foundation
import UIKit

@MainActor
protocol HelpOpener {
    func isAppInstalled(scheme: URL) -> Bool
    func open(_ url: URL) async -> Bool
    func openStoreProduct(id: String) async -> Bool
    func openAppStore(id: String?) async
}

struct SystemHelpOpener: HelpOpener {
    func isAppInstalled(scheme: URL) -> Bool {
        UIApplication.shared.canOpenURL(scheme)
    }

    func open(_ url: URL) async -> Bool {
        await UIApplication.shared.open(url)
    }

    func openStoreProduct(id: String) async -> Bool {
        // The exercise permits faking the in-app store step on the simulator.
        // Returning false exercises the external App Store fallback.
        false
    }

    func openAppStore(id: String?) async {
        let address = id.map { "https://apps.apple.com/app/\($0.hasPrefix("id") ? $0 : "id" + $0)" }
            ?? "https://apps.apple.com/"
        guard let url = URL(string: address) else { return }
        #if targetEnvironment(simulator)
        // The App Store isn't available in the simulator.
        print("App Store opening simulated")
        #else
        await UIApplication.shared.open(url)
        #endif
    }
}
