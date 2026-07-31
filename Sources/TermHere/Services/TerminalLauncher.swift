import AppKit
import Foundation
import TermHereKit

enum TerminalLauncherError: LocalizedError {
    case applicationNotInstalled(String)
    case customApplicationMissing
    case customApplicationUnavailable
    case customExecutableNotRunnable
    case launchRejected

    var errorDescription: String? {
        switch self {
        case let .applicationNotInstalled(name):
            "\(name) is not installed anymore. Open TermHere settings and choose another terminal."
        case .customApplicationMissing:
            "Choose the terminal application TermHere should open."
        case .customApplicationUnavailable:
            "The custom terminal application could not be found. Choose it again in TermHere settings."
        case .customExecutableNotRunnable:
            "The custom terminal command is not executable. Choose the terminal’s command-line executable."
        case .launchRejected:
            "macOS did not open the terminal."
        }
    }
}

@MainActor
struct TerminalLauncher {
    private let workspace = NSWorkspace.shared

    func launch(directoryURL: URL, preferences: PreferencesStore) async throws {
        let plan = try makePlan(directoryURL: directoryURL, preferences: preferences)
        try await execute(plan)
    }

    private func makePlan(
        directoryURL: URL,
        preferences: PreferencesStore
    ) throws -> TerminalLaunchPlan {
        switch preferences.terminalID {
        case .warp:
            guard TerminalCatalog.applicationURL(for: .warp) != nil else {
                throw TerminalLauncherError.applicationNotInstalled("Warp")
            }
            return try TerminalLaunchPlanner.warp(
                directoryURL: directoryURL,
                opensNewWindow: preferences.warpOpensNewWindow
            )

        case .appleTerminal, .iTerm2, .ghostty:
            guard let applicationURL = TerminalCatalog.applicationURL(for: preferences.terminalID) else {
                let name: String = switch preferences.terminalID {
                case .appleTerminal: "Terminal"
                case .iTerm2: "iTerm2"
                case .ghostty: "Ghostty"
                default: "The selected terminal"
                }
                throw TerminalLauncherError.applicationNotInstalled(name)
            }
            return TerminalLaunchPlanner.application(
                applicationURL: applicationURL,
                directoryURL: directoryURL
            )

        case .customApplication:
            guard !preferences.customApplicationPath.isEmpty else {
                throw TerminalLauncherError.customApplicationMissing
            }
            let applicationURL = URL(fileURLWithPath: preferences.customApplicationPath)
            guard FileManager.default.fileExists(atPath: applicationURL.path) else {
                throw TerminalLauncherError.customApplicationUnavailable
            }
            return TerminalLaunchPlanner.application(
                applicationURL: applicationURL,
                directoryURL: directoryURL
            )

        case .customCommand:
            let executableURL: URL?
            if preferences.customExecutablePath.isEmpty {
                executableURL = nil
            } else {
                guard FileManager.default.isExecutableFile(
                    atPath: preferences.customExecutablePath
                ) else {
                    throw TerminalLauncherError.customExecutableNotRunnable
                }
                executableURL = URL(fileURLWithPath: preferences.customExecutablePath)
            }
            return try TerminalLaunchPlanner.customCommand(
                executableURL: executableURL,
                argumentTemplates: preferences.customArgumentTemplates,
                directoryURL: directoryURL
            )
        }
    }

    private func execute(_ plan: TerminalLaunchPlan) async throws {
        switch plan {
        case let .openURL(url):
            guard workspace.open(url) else {
                throw TerminalLauncherError.launchRejected
            }

        case let .openApplication(applicationURL, directoryURL):
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = true
            configuration.addsToRecentItems = false

            try await withCheckedThrowingContinuation { (
                continuation: CheckedContinuation<Void, Error>
            ) in
                workspace.open(
                    [directoryURL],
                    withApplicationAt: applicationURL,
                    configuration: configuration
                ) { _, error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: ())
                    }
                }
            }

        case let .runExecutable(executableURL, arguments, workingDirectoryURL):
            let process = Process()
            process.executableURL = executableURL
            process.arguments = arguments
            process.currentDirectoryURL = workingDirectoryURL
            try process.run()
        }
    }
}
