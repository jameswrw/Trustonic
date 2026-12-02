import SwiftUI
import AppCore

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            DemoView()
        }
    }
    
    let configManager = ConfigManager()
    init() {
        URLProtocol.registerClass(MockURLProtocol.self)
        configManager.storeShippedConfig()
    }
}
