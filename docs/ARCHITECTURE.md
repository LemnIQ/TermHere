# Architecture

TermHere has two launch paths inside one signed app bundle.

## Setup launch

The app shows its SwiftUI setup window when:

- setup has not been completed;
- it is launched with `--settings` or `--setup`; or
- Option is held during launch.

The window is hosted in a small AppKit lifecycle boundary so the normal toolbar
action does not create or flash a window.

## Toolbar launch

After setup, a normal launch:

1. runs a short AppleScript that asks Finder for its selection or front window;
2. resolves the selected folder, selected file’s parent, current folder, or
   home-directory fallback;
3. builds a typed launch plan for the configured terminal;
4. opens the terminal; and
5. terminates TermHere.

## Finder button setup

The alias in ~/Applications points at the installed bundle. A separate
icon set uses the circular drawing at every resolution. FinderToolbar
rebuilds the ordered item list and the matching index-keyed metadata.
FinderAlias isolates the legacy alias format used in Finder preferences.
FinderButtonInstaller checks the snapshot before writing, keeps a local
backup, and rechecks the saved layout after Finder relaunches. Unknown
formats fall back to revealing the shortcut for manual placement.

## Terminal adapters

Built-in adapters use the narrowest native mechanism:

- Warp uses its documented `warp://action/new_tab` or `new_window` URI.
- Terminal, iTerm2, Ghostty, and custom applications use `NSWorkspace` to open
  the directory with the chosen application.
- Custom commands use `Foundation.Process` with a chosen executable and an
  array of arguments. No shell parses the input.

The pure launch-plan construction and Finder path precedence live in
`TermHereKit`, where they can be unit tested without controlling Finder or
opening a real terminal.

## Signing boundary

The app is not sandboxed. Hardened runtime release signatures include
`com.apple.security.automation.apple-events`, and `Info.plist` includes
`NSAppleEventsUsageDescription`. Those two pieces let a signed build request
macOS Automation permission for Finder.
