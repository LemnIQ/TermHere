import AppKit
import SwiftUI

@main
struct TermHereApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let preferences = PreferencesStore()
    private lazy var coordinator = AppCoordinator(preferences: preferences)
    private var setupWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        if shouldShowSetup {
            showSetupWindow()
        } else {
            NSApp.setActivationPolicy(.accessory)
            Task {
                let succeeded = await coordinator.runFinderAction()
                if succeeded {
                    NSApp.terminate(nil)
                } else {
                    showSetupWindow(initialSection: .behavior)
                }
            }
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        if !flag {
            showSetupWindow()
        }
        return true
    }

    private var shouldShowSetup: Bool {
        let arguments = Set(CommandLine.arguments.dropFirst())
        let optionIsPressed = CGEventSource
            .flagsState(.combinedSessionState)
            .contains(.maskAlternate)

        return !preferences.setupComplete
            || arguments.contains("--settings")
            || arguments.contains("--setup")
            || optionIsPressed
    }

    private func showSetupWindow(initialSection: SetupSection = .terminal) {
        if let setupWindow {
            NSApp.setActivationPolicy(.regular)
            setupWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        NSApp.setActivationPolicy(.regular)

        let rootView = SetupRootView(
            preferences: preferences,
            coordinator: coordinator,
            initialSection: initialSection
        ) { [weak self] in
            self?.preferences.setupComplete = true
            NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
            NSApp.terminate(nil)
        }

        let hostingController = NSHostingController(rootView: rootView)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 860, height: 590),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "TermHere"
        window.minSize = NSSize(width: 780, height: 540)
        window.contentViewController = hostingController
        window.delegate = self
        window.center()
        window.setFrameAutosaveName("TermHereSetupWindow")

        setupWindow = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func windowWillClose(_ notification: Notification) {
        setupWindow = nil
    }
}
