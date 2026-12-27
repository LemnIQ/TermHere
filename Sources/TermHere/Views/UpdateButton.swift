import SwiftUI

struct UpdateButton: View {
    @State private var checking = false
    @State private var showingResult = false
    @State private var result: UpdateChecker.Result?
    @Environment(\.openURL) private var openURL

    private let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Unknown"

    var body: some View {
        HStack {
            Button(checking ? "Checking…" : "Check for Updates…") {
                checking = true
                Task {
                    result = try? await UpdateChecker.check(installed: version)
                    checking = false
                    showingResult = true
                }
            }
            .disabled(checking)
            .help("Check GitHub for a newer version of TermHere")
            Spacer()
            Text(version)
                .monospacedDigit()
                .foregroundStyle(.white.opacity(0.75))
        }
        .font(.caption)
        .buttonStyle(.plain)
        .padding(.horizontal, 24)
        .alert(title, isPresented: $showingResult) {
            if result != .current {
                Button("View Release") { openURL(UpdateChecker.releases) }
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text(message)
        }
    }

    private var title: String {
        switch result {
        case .current: "You’re up to date"
        case .available: "Update available"
        case nil: "Couldn’t check for updates"
        }
    }

    private var message: String {
        switch result {
        case .current: "No newer release is available for TermHere \(version)."
        case let .available(latest): "TermHere \(latest) is available. You have \(version). Download the update from GitHub and replace TermHere in Applications."
        case nil: "Try again later or check the latest release on GitHub."
        }
    }
}
