//
//  RequestHelpView.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import SwiftUI
import AppCore

struct RequestHelpView: View {
    @State var viewModel: RequestHelpViewModel
    
    var body: some View {
        helpContent
        .sheet(item: $viewModel.presentation, onDismiss: viewModel.presentationDidDismiss) { presentation in
            switch presentation {
            case .page(let url):
                HelpPageView(url: url)
            case .install(let app):
                InstallHelpView(viewModel: viewModel, app: app)
            }
        }
    }

    private var helpContent: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 0) {
                    Spacer(minLength: 32)

                    if viewModel.isHelpAvailable() {
                        Badge(symbol: "?", outlineColour: .blue, backgroundColour: .blue.opacity(0.12))
                    } else {
                        Badge(symbol: "!", outlineColour: .gray, backgroundColour: .clear)
                    }
                    if let title = viewModel.requestHelpTitle() {
                        Text(title)
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                            .padding(.top, 32)
                    }

                    if let message = viewModel.requestHelpMessage() {
                        Text(message)
                            .font(.title3)
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 12)
                    }
                    Spacer(minLength: 32)

                    if let ctaText = viewModel.ctaText() {
                        CapsuleButton(ctaText: ctaText) {
                            await viewModel.performAction()
                        }
                    }
                }
                .padding(.horizontal)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
        }
    }
}

#Preview("Long text, largest size") {
    let json = """
    {
      "defaultLanguage": "en",
      "strings": {
        "en": {
          "title": "A long translated title explaining how to request assistance",
          "message": "Choose the most suitable way to get help with your device. This longer translation checks that the complete message remains available when the preferred text size is very large.",
          "openPage": "Open the detailed help and support information page"
        }
      },
      "helpUrl": "https://example.com/help",
      "features": { "requestHelp": true }
    }
    """
    let config = try? JSONDecoder().decode(Config.self, from: Data(json.utf8))
    RequestHelpView(viewModel: RequestHelpViewModel(demoConfig: .helpPage, config: config))
        .dynamicTypeSize(.accessibility5)
        .preferredColorScheme(.dark)
}
