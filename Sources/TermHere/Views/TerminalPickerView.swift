import AppKit
import SwiftUI
import TermHereKit
import UniformTypeIdentifiers

struct TerminalPickerView: View {
    @ObservedObject var preferences: PreferencesStore
    let onContinue: () -> Void

    private let options = TerminalCatalog.availableOptions()

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Installed terminals")
                .font(.headline)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ],
                spacing: 12
            ) {
                ForEach(options) { option in
                    TerminalCard(
                        option: option,
                        isSelected: preferences.terminalID == option.id
                    ) {
                        preferences.terminalID = option.id
                    }
                }
            }

            customConfiguration

            Spacer(minLength: 8)

            HStack {
                Text("You can change this later by Option-clicking the Finder button.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Button("Continue", action: onContinue)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!preferences.isConfigurationReady)
            }
        }
        .padding(28)
    }

    @ViewBuilder
    private var customConfiguration: some View {
        switch preferences.terminalID {
        case .customApplication:
            CustomApplicationEditor(preferences: preferences)
        case .customCommand:
            CustomCommandEditor(preferences: preferences)
        default:
            EmptyView()
        }
    }
}

private struct TerminalCard: View {
    let option: TerminalOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Group {
                    if let icon = option.icon {
                        Image(nsImage: icon)
                            .resizable()
                            .scaledToFit()
                    } else {
                        Image(systemName: option.id == .customCommand ? "chevron.left.forwardslash.chevron.right" : "app.dashed")
                            .font(.system(size: 23, weight: .medium))
                            .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                            .padding(7)
                    }
                }
                .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 3) {
                    Text(option.name)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(option.detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(
                        isSelected ? Color.accentColor : Color.secondary.opacity(0.45)
                    )
            }
            .padding(13)
            .background(
                isSelected ? Color.accentColor.opacity(0.09) : Color.primary.opacity(0.035),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        isSelected ? Color.accentColor.opacity(0.72) : Color.primary.opacity(0.08),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(option.name), \(isSelected ? "selected" : "not selected")")
    }
}

private struct CustomApplicationEditor: View {
    @ObservedObject var preferences: PreferencesStore

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "app.badge.checkmark")
                .font(.title2)
                .foregroundStyle(.tint)

            VStack(alignment: .leading, spacing: 3) {
                Text("Terminal application")
                    .font(.callout.weight(.semibold))
                Text(applicationName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("Choose App…", action: chooseApplication)
        }
        .padding(13)
        .background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 12))
    }

    private var applicationName: String {
        guard !preferences.customApplicationPath.isEmpty else {
            return "No application chosen"
        }
        return URL(fileURLWithPath: preferences.customApplicationPath)
            .deletingPathExtension()
            .lastPathComponent
    }

    private func chooseApplication() {
        let panel = NSOpenPanel()
        panel.title = "Choose a terminal application"
        panel.prompt = "Choose"
        panel.directoryURL = URL(fileURLWithPath: "/Applications", isDirectory: true)
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.applicationBundle]

        if panel.runModal() == .OK, let url = panel.url {
            preferences.customApplicationPath = url.path
        }
    }
}

private struct CustomCommandEditor: View {
    @ObservedObject var preferences: PreferencesStore

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Executable")
                        .font(.callout.weight(.semibold))
                    Text(preferences.customExecutablePath.isEmpty
                        ? "No executable chosen"
                        : preferences.customExecutablePath)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer()
                Button("Choose…", action: chooseExecutable)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("Arguments · one per line")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                TextEditor(text: $preferences.customArgumentsText)
                    .font(.system(.caption, design: .monospaced))
                    .frame(height: 62)
                    .scrollContentBackground(.hidden)
                    .padding(7)
                    .background(.background.opacity(0.7), in: RoundedRectangle(cornerRadius: 8))
                Text("Use {path} for the Finder folder. The command runs directly, never through a shell.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(13)
        .background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 12))
    }

    private func chooseExecutable() {
        let panel = NSOpenPanel()
        panel.title = "Choose the terminal executable"
        panel.prompt = "Choose"
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.showsHiddenFiles = true

        if panel.runModal() == .OK, let url = panel.url {
            preferences.customExecutablePath = url.path
        }
    }
}
