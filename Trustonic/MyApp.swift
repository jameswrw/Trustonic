import SwiftUI
import AppCore

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            DemoView()
        }
    }
    
    init() {
        URLProtocol.registerClass(MockURLProtocol.self)
    }
}
