//
//  RadioButtonView.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import SwiftUI

struct RadioButtonView: View {
    
    @Binding var viewModel: DemoViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(DemoConfig.allCases) { config in
                Button {
                    viewModel.demoConfig = config
                } label: {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(viewModel.demoConfig == config ? .blue : .clear)
                            .overlay(
                                Circle().stroke(
                                    viewModel.demoConfig == config ? .blue : Color.gray.opacity(0.4),
                                    lineWidth: 2
                                )
                            )
                            .frame(width: 20, height: 20)
                        Text(config.rawValue)
                            .foregroundStyle(.primary)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(viewModel.demoConfig == config ? .isSelected : [])
            }
        }
    }
}

#Preview {
    @Previewable @State var viewModel = DemoViewModel()
    RadioButtonView(viewModel: $viewModel)
}
