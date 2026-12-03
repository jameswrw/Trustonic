//
//  RadioButtonView.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import SwiftUI

struct RadioButtonView<Option: Identifiable & Equatable, Label: View>: View {
    let options: [Option]
    @Binding var selection: Option
    @ViewBuilder let label: (Option) -> Label

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(options) { option in
                Button {
                    selection = option
                } label: {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(selection == option ? .blue : .clear)
                            .overlay(
                                Circle().stroke(
                                    selection == option ? .blue : Color.gray.opacity(0.4),
                                    lineWidth: 2
                                )
                            )
                            .frame(width: 20, height: 20)
                        label(option)
                            .foregroundStyle(.primary)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == option ? .isSelected : [])
            }
        }
    }
}

#Preview {
    @Previewable @State var selection = DemoConfig.partnerApp
    RadioButtonView(options: DemoConfig.allCases, selection: $selection) { config in
        Text(config.rawValue)
    }
}
