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

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 48)

            Text("?")
                .font(.title2.bold())
                .frame(width: 84, height: 84)
                .background(.blue.opacity(0.12), in: Circle())
                .overlay(Circle().stroke(.blue, lineWidth: 2))
                .accessibilityHidden(true)

            Text(viewModel.config?.strings.en?.title ?? "Request help")
                .font(.title2.bold())
                .padding(.top, 32)

            Text(viewModel.config?.strings.en?.message ?? "Choose how to get help with your device.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 12)

            Spacer(minLength: 48)

            Button {
                if let scheme = viewModel.config?.apps.first(where: \.isHelpApp)?.urlScheme,
                   let url = URL(string: scheme) {
                    openURL(url)
                }
            } label: {
                Text(viewModel.config?.strings.en?.openApp ?? "Open partner app")
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(.blue.opacity(0.12), in: Capsule())
                    .overlay(Capsule().stroke(.blue, lineWidth: 3))
            }
            .buttonStyle(.plain)
            .padding(.bottom, 40)
        }
        .padding()
        .task {
            await viewModel.config = ConfigManager().download(config: viewModel.demoConfig)
        }
    }
}

#Preview {
    RequestHelpView(viewModel: RequestHelpViewModel(demoConfig: .partnerApp))
}
