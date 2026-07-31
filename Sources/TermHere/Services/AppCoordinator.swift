import Foundation
import OSLog

@MainActor
final class AppCoordinator: ObservableObject {
    @Published private(set) var status: ActionStatus = .idle

    private let preferences: PreferencesStore
    private let finderLocationService = FinderLocationService()
    private let terminalLauncher = TerminalLauncher()
    private let logger = Logger(subsystem: "com.jakerains.TermHere", category: "action")

    init(preferences: PreferencesStore) {
        self.preferences = preferences
    }

    func runFinderAction() async -> Bool {
        status = .running

        do {
            let directoryURL = try finderLocationService.currentDirectoryURL()
            logger.info("Opening terminal for \(directoryURL.path, privacy: .private)")
            try await terminalLauncher.launch(
                directoryURL: directoryURL,
                preferences: preferences
            )
            status = .success("Opened \(directoryURL.lastPathComponent)")
            return true
        } catch {
            logger.error("Finder action failed: \(error.localizedDescription, privacy: .public)")
            status = .failure(error.localizedDescription)
            return false
        }
    }

    func resetStatus() {
        status = .idle
    }
}
