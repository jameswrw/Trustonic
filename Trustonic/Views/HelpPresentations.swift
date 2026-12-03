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

struct InstallHelpView: View {
    let viewModel: RequestHelpViewModel
    let app: ConfigApp

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Badge(
                    systemImage: "arrow.down",
                    outlineColour: .blue,
                    backgroundColour: .blue.opacity(0.12)
                )
                
                if let title = viewModel.text(.installTitle) {
                    Text(title).font(.title2.bold())
                }
                if let message = viewModel.text(.installMessage) {
                    Text(message).multilineTextAlignment(.center)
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
        .presentationDetents([.medium, .large])
    }
}
