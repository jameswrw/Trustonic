//
//  CapsuleButton.swift
//  Trustonic
//
//  Created by James Weatherley on 03/12/2026.
//

import SwiftUI

struct CapsuleButton: View {
    let ctaText: String
    let action: () async -> Void
    
    var body: some View {
        Button {
            Task { await action() }
        } label: {
            Text(ctaText)
                .font(.headline)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(.blue.opacity(0.12), in: Capsule())
                .overlay(Capsule().stroke(.blue, lineWidth: 3))
        }
        .buttonStyle(.plain)
        .padding(.bottom, 40)    }
}

#Preview {
    CapsuleButton(ctaText: "Tap Me") {
        print("Hello")
    }
}
