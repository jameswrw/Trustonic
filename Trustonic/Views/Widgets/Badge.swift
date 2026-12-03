//
//  Badge.swift
//  Trustonic
//
//  Created by James Weatherley on 03/12/2026.
//

import SwiftUI

struct Badge: View {
    let content: Text
    let outlineColour: Color
    let backgroundColour: Color

    init(symbol: Character, outlineColour: Color, backgroundColour: Color) {
        self.content = Text(String(symbol))
        self.outlineColour = outlineColour
        self.backgroundColour = backgroundColour
    }

    init(systemImage: String, outlineColour: Color, backgroundColour: Color) {
        self.content = Text(Image(systemName: systemImage))
        self.outlineColour = outlineColour
        self.backgroundColour = backgroundColour
    }

    var body: some View {
        content
            .font(.title2.bold())
            .frame(width: 84, height: 84)
            .background(backgroundColour, in: Circle())
            .overlay(Circle().stroke(outlineColour, lineWidth: 2))
            .accessibilityHidden(true)
    }
}

#Preview("Blue ?") {
    Badge(symbol: "?", outlineColour: .blue, backgroundColour: .blue.opacity(0.12))
}

#Preview("Grey !") {
    Badge(symbol: "!", outlineColour: .gray, backgroundColour: .clear)
}
