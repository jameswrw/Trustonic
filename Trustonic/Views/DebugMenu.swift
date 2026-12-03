//
//  DebugMenu.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import SwiftUI

struct DebugMenu: View {
    
    @Binding var viewModel: DebugOptions
    var resetConfig: () -> Void = {}
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Debug menu")
                    .font(.title2.bold())
                Spacer()
            }
            .padding(.bottom, 24)
            
            Text("Pull to update config type")
            RadioButtonView(options: ConfigOption.allCases, selection: $viewModel.configOption) { config in
                Text(config.rawValue)
            }
            .padding(.bottom, 24)
            
            Stepper("Pull to update config version: \(viewModel.configVersion)", value: $viewModel.configVersion, in: 1...Int.max)
                .padding(.bottom, 24)
            
            Button("Reset applied config to v1", action: resetConfig)
                .padding(.bottom, 24)

            Toggle("Simulate partner app installed", isOn: $viewModel.simulateAppInstalled)
                .padding(.bottom, 24)

            Text("Network speed")
            Text("Simulated latency: \(viewModel.latencyMilliseconds) ms")
                .font(.subheadline)
            HStack {
                Label("", systemImage: "tortoise.fill")
                Slider(value: $viewModel.networkSpeed, in: 100...2000)
                Label("", systemImage: "hare.fill")
            }
            Spacer()
        }
        .padding()
    }
}

#Preview {
    @Previewable @State var viewModel = DebugOptions(debugOption: .valid)
    DebugMenu(viewModel: $viewModel)
}
