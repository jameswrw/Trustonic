//
//  RequestHelpView.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

import SwiftUI

struct RequestHelpView: View {
    
    @State var viewModel: RequestHelpViewModel
    
    var body: some View {
        Text(viewModel.demoConfig.rawValue)
    }
}

#Preview {
    RequestHelpView(viewModel: RequestHelpViewModel(demoConfig: .partnerApp))
}
