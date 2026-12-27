import AppKit
import SwiftUI

struct FinderSetupView: View {
    let isConfigured: Bool
    let isConfigurationReady: Bool
    let onBack: () -> Void
    let onFinish: () -> Void

    private let installer = FinderButtonInstaller()
    @State private var installed = false
    @State private var needsRepair = false
    @State private var busy = false
    @State private var removing = false
    @State private var confirming = false
    @State private var feedback: String?
    @State private var manual = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FinderToolbarPreview()
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(needsRepair ? "Update your Finder button" :
                            installed ? "TermHere is in your toolbar" : "Open a terminal with one click")
                        .font(.headline)
                    Text("TermHere Glass is a shortcut in ~/Applications. Click it to open a terminal or Option-click for settings.")
                        .font(.callout).foregroundStyle(.secondary)
                    HStack {
                        Button(installed ? "Repair Finder Button" : "Add to Finder") {
                            removing = false
                            confirming = true
                        }
                        .buttonStyle(.borderedProminent)
                        if installed {
                            Button("Remove from Finder", role: .destructive) {
                                removing = true
                                confirming = true
                            }
                        }
                        if busy { ProgressView().controlSize(.small) }
                    }
                    if let feedback {
                        Text(feedback).font(.callout).textSelection(.enabled)
                    }
                    Divider()
                    DisclosureGroup("Manual setup", isExpanded: $manual) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Hold Command and drag the shortcut into Finder’s toolbar until you see a green plus. To remove it, Command-drag it out of the toolbar.")
                                .font(.callout).foregroundStyle(.secondary)
                            HStack {
                                Button("Show Shortcut") { revealShortcut() }
                                Button("Show App") { reveal(Bundle.main.bundleURL) }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 6)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(4)
            }

            if !isConfigurationReady {
                Text("Choose an available terminal before saving.").font(.caption).foregroundStyle(.orange)
            }
            HStack {
                Button("Back", action: onBack)
                Spacer()
                Button(isConfigured ? "Save & Close" : "Finish Setup", action: onFinish)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!isConfigurationReady)
            }
        }
        .padding(24)
        .disabled(busy)
        .onAppear { refresh() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            if !busy { refresh() }
        }
        .alert(removing ? "Remove the Finder button?" : "Set up the Finder button?", isPresented: $confirming) {
            Button(removing ? "Remove & Relaunch Finder" : "Set Up & Relaunch Finder") {
                Task { await applyChange() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("TermHere will back up your toolbar and relaunch Finder. Wait for file transfers to finish first. This change takes effect immediately. Your terminal settings are saved separately.")
        }
    }

    private func refresh() {
        do {
            let toolbar = try installer.toolbar()
            installed = toolbar.hasButton
            needsRepair = installed && (!toolbar.hasSingleAlias || !installer.aliasWorks)
        } catch {
            feedback = error.localizedDescription
            manual = true
        }
    }

    private func applyChange() async {
        busy = true
        defer { busy = false }
        do {
            try installer.update(remove: removing)
            try await installer.refreshFinder(removing: removing)
            feedback = removing ? "Button removed. The shortcut is still available." :
                "Finder refreshed. Look for the round folder in the toolbar."
            manual = false
        } catch {
            feedback = error.localizedDescription
            manual = true
        }
        refresh()
    }

    private func reveal(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    private func revealShortcut() {
        do {
            try installer.prepareAlias()
            reveal(installer.alias)
        } catch {
            feedback = error.localizedDescription
        }
    }
}

private struct FinderToolbarPreview: View {
    private static let shortcutIcon = NSImage(contentsOf: FinderButtonInstaller().artwork)
        ?? NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath)

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                HStack(spacing: 5) {
                    Circle().fill(.red.opacity(0.8)).frame(width: 11, height: 11)
                    Circle().fill(.yellow.opacity(0.8)).frame(width: 11, height: 11)
                    Circle().fill(.green.opacity(0.8)).frame(width: 11, height: 11)
                }

                Spacer()

                Image(systemName: "chevron.left")
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)

                Spacer()

                Label("Code", systemImage: "folder.fill")
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 13)
                    .padding(.vertical, 7)
                    .background(.primary.opacity(0.055), in: Capsule())

                Spacer()

                Image(nsImage: Self.shortcutIcon)
                    .resizable()
                    .frame(width: 32, height: 32)
            }
            .foregroundStyle(.secondary)
            .padding(.horizontal, 16)
            .frame(height: 58)
            .background(.ultraThinMaterial)
        }
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(Color.primary.opacity(0.1))
        }
        .shadow(color: .black.opacity(0.06), radius: 12, y: 5)
    }
}
