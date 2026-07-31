import SwiftUI
import TermHereKit

struct BehaviorView: View {
    @ObservedObject var preferences: PreferencesStore
    @ObservedObject var coordinator: AppCoordinator
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if preferences.terminalID == .warp {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Warp destination")
                        .font(.headline)

                    Picker("Open folders in", selection: $preferences.warpOpensNewWindow) {
                        Text("A new tab").tag(false)
                        Text("A new window").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Which folder opens?")
                    .font(.headline)

                FolderRule(
                    symbol: "folder.fill",
                    title: "Selected folder",
                    detail: "If you selected a folder, TermHere uses it."
                )
                FolderRule(
                    symbol: "doc.fill",
                    title: "Selected file’s folder",
                    detail: "A selected file opens its containing folder."
                )
                FolderRule(
                    symbol: "macwindow",
                    title: "Current Finder location",
                    detail: "With no selection, the front Finder window wins."
                )
            }
            .padding(16)
            .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Try the real action")
                            .font(.headline)
                        Text("Finder may ask for Automation permission the first time.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button {
                        Task { await coordinator.runFinderAction() }
                    } label: {
                        if coordinator.status.isRunning {
                            ProgressView()
                                .controlSize(.small)
                                .frame(width: 76)
                        } else {
                            Label("Test now", systemImage: "play.fill")
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(coordinator.status.isRunning)
                }

                ActionStatusView(status: coordinator.status)
            }
            .padding(16)
            .background(.blue.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))

            Spacer()

            HStack {
                Label("TermHere quits immediately after a successful toolbar click.", systemImage: "power")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Button("Continue", action: onContinue)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(28)
        .onDisappear {
            if case .success = coordinator.status {
                coordinator.resetStatus()
            }
        }
    }
}

private struct FolderRule: View {
    let symbol: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .frame(width: 24)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.tint)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.callout.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }
}

private struct ActionStatusView: View {
    let status: ActionStatus

    var body: some View {
        switch status {
        case .idle, .running:
            EmptyView()
        case let .success(message):
            Label(message, systemImage: "checkmark.circle.fill")
                .font(.caption)
                .foregroundStyle(.green)
        case let .failure(message):
            Label {
                Text(message)
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill")
            }
            .font(.caption)
            .foregroundStyle(.orange)
        }
    }
}
