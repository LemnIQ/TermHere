import AppKit
import Foundation
import TermHereKit

enum TerminalLauncherError: LocalizedError {
    case applicationNotInstalled(String)
    case customApplicationMissing
    case customApplicationUnavailable
    case customExecutableNotRunnable
    case commandFailed(Int32)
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
        case let .commandFailed(status):
            "The terminal command stopped with status \(status). Check the executable and arguments."
        case .launchRejected:
            "macOS did not open the terminal."
        }
    }
}

@MainActor
struct TerminalLauncher {
    private let workspace = NSWorkspace.shared

    func execute(_ plan: TerminalLaunchPlan) async throws -> String {
        switch plan {
        case let .openURL(url):
            guard workspace.open(url) else {
                throw TerminalLauncherError.launchRejected
            }

            return "Sent folder to Warp"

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

            return "Opened \(directoryURL.lastPathComponent)"

        case let .runExecutable(executableURL, arguments, workingDirectoryURL):
            let process = Process()
            process.executableURL = executableURL
            process.arguments = arguments
            process.currentDirectoryURL = workingDirectoryURL
            try process.run()

            // Some commands stay alive for the whole terminal session.
            let deadline = ContinuousClock.now + .milliseconds(250)
            while process.isRunning && ContinuousClock.now < deadline {
                try await Task.sleep(for: .milliseconds(10))
            }
            if !process.isRunning {
                guard process.terminationReason == .exit, process.terminationStatus == 0 else {
                    throw TerminalLauncherError.commandFailed(process.terminationStatus)
                }
                return "Command completed for \(workingDirectoryURL.lastPathComponent)"
            }
            return "Command started for \(workingDirectoryURL.lastPathComponent)"
        }
    }
}
