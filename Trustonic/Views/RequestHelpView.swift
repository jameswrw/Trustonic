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
    @Environment(\.openURL) private var openURL
    @State private var isLoading = true

    var body: some View {
        Group {
            if isLoading {
                ProgressView("Loading help…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                helpContent
            }
        }
        .task {
            isLoading = true
            let config = await ConfigManager().download(config: viewModel.demoConfig)
            guard !Task.isCancelled else { return }
            viewModel.config = config
            isLoading = false
        }
    }

    private var helpContent: some View {
        VStack(spacing: 0) {
            Text(viewModel.demoConfig.rawValue)
            Spacer(minLength: 48)

            if viewModel.isHelpAvailable() {
                Badge(symbol: "?", outlineColour: .blue, backgroundColour: .blue.opacity(0.12))
            } else {
                Badge(symbol: "!", outlineColour: .gray, backgroundColour: .clear)
            }
            if let title = viewModel.requestHelpTitle() {
                Text(title)
                    .font(.title2.bold())
                    .padding(.top, 32)
            }
            
            if let message = viewModel.requestHelpMessage() {
                Text(message)
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 12)
            }
            Spacer(minLength: 48)

            Button {
                if let scheme = viewModel.config?.apps?.first(where: \.isHelpApp)?.urlScheme,
                   let url = URL(string: scheme) {
                    openURL(url)
                }
            } label: {
                if let ctaText = viewModel.ctaText()
                , viewModel.isHelpAvailable() {
                    Text(ctaText)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(.blue.opacity(0.12), in: Capsule())
                        .overlay(Capsule().stroke(.blue, lineWidth: 3))
                }
            }
            .buttonStyle(.plain)
            .padding(.bottom, 40)
        }
        .padding()
    }
}

#Preview {
    RequestHelpView(viewModel: RequestHelpViewModel(demoConfig: .partnerApp))
}
