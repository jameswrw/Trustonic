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
            Spacer()
        }
        .padding()
    }
}

#Preview {
    DebugMenu(viewModel: DebugMenuViewModel())
}
