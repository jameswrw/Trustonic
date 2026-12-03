import SwiftUI
import AppCore
import Playgrounds

struct DemoView: View {
    @State private var showingDebugMenu = false
    @State private var showingRequestHelp = false
    @State private var helpSnapshot: Config?
    @Environment(\.scenePhase) private var scenePhase
    @State private var viewModel = DemoViewModel()
    @State var debugOptions = DebugOptions()
    
    private func eventDescription(_ outcome: LogEvent.Event) -> String {
        switch outcome {
        case .refreshApplied(let version):
            "v\(version) applied"
        case .refreshIgnored(let version):
            "v\(version) ignored, not newer"
        case .refreshRejected(let reason):
            switch reason {
            case .invalidJSON: "Refresh rejected: invalid JSON"
            case .missingDefaultLanguage: "Refresh rejected: default language has no strings"
            case .invalidConfig: "Refresh rejected: invalid config"
            case .requestFailed: "Refresh rejected: request failed"
            }
        case .tapIgnored:
            "Tap ignored, already opening"
        }
    }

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

                    if viewModel.isRefreshingSelection {
                        ProgressView("Updating config…")
                            .padding(.bottom, 20)
                    }

                    Divider()
                        .padding(.bottom, 14)
                    
                    Text("LOG")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)
                    
                    VStack(alignment: .leading, spacing: 5) {
                        if viewModel.eventLog.events.isEmpty {
                            Text("No events yet")
                        } else {
                            ForEach(viewModel.eventLog.events) { event in
                                HStack(alignment: .firstTextBaseline) {
                                    Text(event.date, format: .dateTime.hour().minute().second())
                                    Text(eventDescription(event.outcome))
                                }
                            }
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    
                    CapsuleButton(ctaText: "Open Request help") {
                        await viewModel.waitForLatestRefresh()
                        helpSnapshot = viewModel.snapshot()
                        showingRequestHelp = true
                    }
                    .padding(.top, 24)
                }
                .padding(24)
                .frame(maxWidth: 500, alignment: .leading)
            }
            .refreshable {
                viewModel.startRefresh(with: debugOptions)
            }
            .navigationDestination(isPresented: $showingRequestHelp) {
                RequestHelpView(viewModel: RequestHelpViewModel(
                    demoConfig: viewModel.demoConfig,
                    config: helpSnapshot,
                    opener: debugOptions.simulateAppInstalled ? SimulatedInstalledAppOpener() : SystemHelpOpener(),
                    eventLog: viewModel.eventLog
                ))
            }
            .navigationDestination(isPresented: $showingDebugMenu) {
                DebugMenu(viewModel: $debugOptions, resetConfig: viewModel.resetConfig)
            }
        }
        .onChange(of: viewModel.demoConfig) {
            let latest = max(viewModel.appliedVersion ?? 0, viewModel.latestRequestedVersion ?? 0)
            if debugOptions.configVersion <= latest, latest < Int.max {
                debugOptions.configVersion = latest + 1
            }
            viewModel.startRefresh(with: debugOptions)
        }
        .task {
            await viewModel.updateConfig(with: debugOptions)
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if oldPhase != .active && newPhase == .active {
                Task { await viewModel.updateConfig(with: debugOptions) }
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
