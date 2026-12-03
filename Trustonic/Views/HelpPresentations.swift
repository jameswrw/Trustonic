import SwiftUI
import SafariServices
import AppCore

struct HelpPageView: UIViewControllerRepresentable {
    let url: URL
    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator {
        Coordinator(dismiss: dismiss)
    }

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}

    final class Coordinator: NSObject, SFSafariViewControllerDelegate {
        private let dismiss: DismissAction

        init(dismiss: DismissAction) {
            self.dismiss = dismiss
        }

        func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
            dismiss()
        }
    }
}

#Preview("Install sheet, largest size") {
    let json = """
    {
      "defaultLanguage": "en",
      "strings": {
        "en": {
          "installTitle": "Install the partner application to request help",
          "installMessage": "Install the partner application to get assistance with your device and view your available support options.",
          "installButton": "Install the partner application"
        }
      },
      "apps": [{ "bundleId": "com.example.partner", "isHelpApp": true }],
      "features": { "requestHelp": true }
    }
    """
    let config = try? JSONDecoder().decode(Config.self, from: Data(json.utf8))
    if let config, let app = config.apps.first {
        InstallHelpView(
            viewModel: RequestHelpViewModel(demoConfig: .partnerApp, config: config),
            app: app
        )
        .dynamicTypeSize(.accessibility5)
    }
}

struct InstallHelpView: View {
    let viewModel: RequestHelpViewModel
    let app: ConfigApp
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Badge(
                    systemImage: "arrow.down",
                    outlineColour: .blue,
                    backgroundColour: .blue.opacity(0.12)
                )
                
                if let title = viewModel.text(.installTitle) {
                    Text(title)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                }
                if let message = viewModel.text(.installMessage) {
                    Text(message)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let ctaText = viewModel.text(.installButton) {
                    CapsuleButton(ctaText: ctaText) {
                        await viewModel.install(app)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(32)
        }
        .presentationDetents(dynamicTypeSize.isAccessibilitySize ? [.large] : [.medium, .large])
    }
}
