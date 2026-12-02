//
//  RadioButtonView.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import SwiftUI

struct RadioButtonView: View {
    
    private enum DemoConfig: String, CaseIterable, Identifiable {
        case partnerApp = "Partner app"
        case partnerAppWithoutStoreID = "Partner app, no App Store ID"
        case helpPage = "Help page"
        case callSupport = "Call support"
        case noAction = "No action"
        case featureOff = "Feature off"
        case missingTranslation = "Missing translation"
        case invalidConfig = "Invalid config"

        var id: Self { self }
    }
    
    @State private var selectedConfig: DemoConfig = .partnerApp

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(DemoConfig.allCases) { config in
                Button {
                    selectedConfig = config
                } label: {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(selectedConfig == config ? .blue : .clear)
                            .overlay(
                                Circle().stroke(
                                    selectedConfig == config ? .blue : Color.gray.opacity(0.4),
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
                .accessibilityAddTraits(selectedConfig == config ? .isSelected : [])
            }
        }
    }
}

#Preview {
    RadioButtonView()
}
