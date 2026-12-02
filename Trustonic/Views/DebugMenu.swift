//
//  DebugMenu.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import SwiftUI

struct DebugMenu: View {
    
    @State var viewModel: DebugMenuViewModel
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Debug menu")
                    .font(.title2.bold())
                Spacer()
            }
            RadioButtonView(options: DebugOption.allCases, selection: $viewModel.debugOption) { config in
                Text(config.rawValue)
            }
            .padding(.bottom, 24)
            
            Stepper("Pull to update config version: \(viewModel.configVersion)", value: $viewModel.configVersion, in: 1...Int.max)
                .padding(.bottom, 24)
            
            Text("Network speed")
            Text("Adjust the simulated network latency between 2,000ms and 100ms")
                .font(.subheadline)
            HStack {
                Label("", systemImage: "tortoise.fill")
                Slider(value: $viewModel.networkLatency, in: 100...2000)
                Label("", systemImage: "hare.fill")
            }
            Spacer()
        }
        .padding()
    }
}

#Preview {
    DebugMenu(viewModel: DebugMenuViewModel(debugOption: .valid))
}
