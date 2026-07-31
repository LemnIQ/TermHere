import AppKit
import SwiftUI

struct FinderSetupView: View {
    let isConfigured: Bool
    let isConfigurationReady: Bool
    let onBack: () -> Void
    let onFinish: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            FinderToolbarPreview()
                .frame(maxWidth: .infinity)

            VStack(spacing: 11) {
                InstructionRow(
                    number: 1,
                    title: "Keep TermHere in Applications",
                    detail: "The Finder button points to the app, so don’t move it after setup."
                )
                InstructionRow(
                    number: 2,
                    title: "Command-drag TermHere into Finder’s toolbar",
                    detail: "Keep holding Command until the green plus appears, then drop."
                )
                InstructionRow(
                    number: 3,
                    title: "Click to open. Option-click for settings.",
                    detail: "A normal click runs the action and quits. Option-click brings this window back."
                )
            }

            Spacer()

            if !isConfigurationReady {
                Label(
                    "Choose a valid terminal app or executable before finishing setup.",
                    systemImage: "exclamationmark.triangle.fill"
                )
                .font(.caption)
                .foregroundStyle(.orange)
            }

            HStack {
                Button("Back", action: onBack)

                Button("Reveal This App") {
                    NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
                }

                Spacer()

                Button(isConfigured ? "Save & Reveal App" : "Finish Setup & Reveal App", action: onFinish)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!isConfigurationReady)
            }
        }
        .padding(28)
    }
}

private struct FinderToolbarPreview: View {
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

                BrandMark(size: 32)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(.green)
                            .background(.white, in: Circle())
                            .offset(x: 5, y: 4)
                    }
            }
            .foregroundStyle(.secondary)
            .padding(.horizontal, 16)
            .frame(height: 58)
            .background(.ultraThinMaterial)

            HStack {
                Image(systemName: "folder.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(.blue)
                Text("Your Finder window")
                    .font(.headline)
                Spacer()
            }
            .padding(18)
            .frame(height: 76)
            .background(Color.primary.opacity(0.025))
        }
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(Color.primary.opacity(0.1))
        }
        .shadow(color: .black.opacity(0.06), radius: 12, y: 5)
    }
}

private struct InstructionRow: View {
    let number: Int
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 13) {
            Text("\(number)")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 25, height: 25)
                .background(Color.accentColor, in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.callout.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
    }
}
