import AppKit
import SwiftUI

// AppKit owns the only window. A SwiftUI Settings scene also creates its
// own window on some launches, even when its content is EmptyView.
@main
@MainActor
enum TermHereApp {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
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
            performAction()
        }
    }

    private func performAction() {
        NSApp.setActivationPolicy(.accessory)
        Task {
            if await coordinator.runFinderAction() {
                NSApp.terminate(nil)
            } else {
                showSetupWindow(initialSection: .behavior)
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
        if setupWindow != nil { showSetupWindow() }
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

        installSetupMenus()
        let rootView = SetupRootView(
            preferences: preferences,
            coordinator: coordinator,
            initialSection: initialSection
        ) { [weak self] in
            guard let self else { return }
            do {
                try preferences.save()
            } catch {
                NSAlert(error: error).runModal()
                return
            }
            NSApp.terminate(nil)
        }

        let hostingController = NSHostingController(rootView: rootView)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 860, height: 590),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        // Swift owns the window through setupWindow until windowWillClose.
        // AppKit must not also release it when the user closes settings.
        window.isReleasedWhenClosed = false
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

    // The SwiftUI App lifecycle previously supplied these keyboard shortcuts.
    private func installSetupMenus() {
        let bar = NSMenu()
        func menu(_ title: String) -> NSMenu {
            let submenu = NSMenu(title: title)
            bar.addItem(withTitle: title, action: nil, keyEquivalent: "").submenu = submenu
            return submenu
        }

        let application = menu("TermHere")
        application.addItem(withTitle: "About TermHere", action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        application.addItem(.separator())
        application.addItem(withTitle: "Settings…", action: #selector(revealSettings), keyEquivalent: ",").target = self
        application.addItem(withTitle: "Hide TermHere", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        application.addItem(withTitle: "Quit TermHere", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")

        let file = menu("File")
        file.addItem(withTitle: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")

        let edit = menu("Edit")
        edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        edit.addItem(.separator())
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")

        let windows = menu("Window")
        windows.addItem(withTitle: "Minimize", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        windows.addItem(withTitle: "Zoom", action: #selector(NSWindow.performZoom(_:)), keyEquivalent: "")
        NSApp.mainMenu = bar
        NSApp.windowsMenu = windows
    }

    @objc private func revealSettings() {
        showSetupWindow()
    }
}
