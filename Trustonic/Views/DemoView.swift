import SwiftUI
import Playgrounds

struct DemoView: View {
    @State private var showingDebugMenu = false
    @State private var viewModel = DemoViewModel()
    @State var debugOptions = DebugOptions()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Label("Pull to refresh", systemImage: "arrow.down")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 12)
                    
                    HStack {
                        Text("Help Demo")
                            .font(.title2.bold())
                            .onLongPressGesture {
                                showingDebugMenu = true
                            }
                        Spacer()
                        if let version = viewModel.appliedVersion {
                            Text("Applied v\(version)")
                                .font(.body)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 7)
                                .background(.blue.opacity(0.12), in: Capsule())
                                .overlay(Capsule().stroke(.blue, lineWidth: 2))
                        }
                    }
                    .padding(.bottom, 26)
                    
                    Text("CONFIG")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 12)
                    
                    RadioButtonView(options: DemoConfig.allCases, selection: $viewModel.demoConfig) { config in
                        Text(config.rawValue)
                    }
                    .padding(.bottom, 20)
                    
                    Divider()
                        .padding(.bottom, 14)
                    
                    Text("LOG")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text("10:02 v8 applied")
                        Text("10:03 v6 ignored, older")
                        Text("10:04 refresh rejected, invalid")
                        Text("10:05 tap ignored, already opening")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    
                    NavigationLink {
                        RequestHelpView(viewModel: RequestHelpViewModel(demoConfig: viewModel.demoConfig))
                    } label: {
                        Text("Open Request help")
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 17)
                            .background(.blue.opacity(0.12), in: Capsule())
                            .overlay(Capsule().stroke(.blue, lineWidth: 3))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 24)
                }
                .padding(24)
                .frame(maxWidth: 500, alignment: .leading)
            }
            .refreshable {
                await viewModel.updateConfig(with: debugOptions)
            }
            .navigationDestination(isPresented: $showingDebugMenu) {
                DebugMenu(viewModel: $debugOptions)
            }
        }
    }
}

#Preview {
    DemoView()
}

#Playground {
    _ = 1 + 2
}
