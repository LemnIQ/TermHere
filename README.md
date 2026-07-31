<div align="center">
  <img src="./docs/images/termhere-icon.png" width="124" alt="TermHere app icon">

  <h1>TermHere</h1>

  <p><strong>One click from Finder to your terminal.</strong></p>

  <p>
    A tiny native macOS utility that opens the folder in front of you<br>
    in the terminal you actually use—then gets out of the way.
  </p>

  <p>
    <a href="https://github.com/jakerains/TermHere/actions/workflows/build.yml">
      <img src="https://github.com/jakerains/TermHere/actions/workflows/build.yml/badge.svg" alt="Build status">
    </a>
    <img src="https://img.shields.io/badge/macOS-14%2B-111111?logo=apple" alt="macOS 14 or newer">
    <img src="https://img.shields.io/badge/Swift-6.1-F05138?logo=swift&logoColor=white" alt="Swift 6.1">
    <a href="./LICENSE">
      <img src="https://img.shields.io/badge/license-MIT-16A34A" alt="MIT license">
    </a>
  </p>
</div>

<p align="center">
  <img src="./docs/images/termhere-onboarding.png" width="780" alt="TermHere terminal selection screen with Terminal, Warp, another app, and custom command options">
</p>

## A Finder button that behaves like a button

TermHere lives in Finder’s toolbar. Click it and the selected folder opens in
your terminal. If you selected a file, its containing folder opens instead. If
nothing is selected, TermHere uses the front Finder window.

Then TermHere quits.

<table>
  <tr>
    <td width="33%" valign="top">
      <h3>One click</h3>
      No Services submenu, copied path, or <code>cd</code> command.
    </td>
    <td width="33%" valign="top">
      <h3>Your terminal</h3>
      Choose a built-in integration, another app, or a custom CLI.
    </td>
    <td width="33%" valign="top">
      <h3>Nothing resident</h3>
      No daemon, menu-bar item, login item, or background helper.
    </td>
  </tr>
</table>

## Set it up

> **Latest release:** [TermHere 0.1.0](https://github.com/jakerains/TermHere/releases/tag/v0.1.0)
> is a universal, Developer ID signed, Apple-notarized build. Download the ZIP,
> move `TermHere.app` into Applications, and continue below.

1. Download the [latest release](https://github.com/jakerains/TermHere/releases/latest),
   unzip it, and move `TermHere.app` into Applications.
2. Open it once and choose your terminal.
3. Use **Test now** and approve the Finder Automation prompt.
4. Hold <kbd>Command</kbd> and drag `TermHere.app` from Applications into
   Finder’s toolbar. Release it when the green plus appears.
5. Click the toolbar icon whenever you want a terminal in that folder.

Hold <kbd>Option</kbd> while clicking the Finder button to reopen settings.

## Terminal support

| Terminal | How TermHere opens it |
| --- | --- |
| **Terminal** | Native macOS application handoff |
| **Warp** | New tab or new window through Warp’s URI scheme |
| **iTerm2** | Native macOS application handoff |
| **Ghostty** | Native macOS application handoff |
| **Other terminal app** | Pick any app that accepts an opened folder |
| **Custom command** | Pick an executable and supply arguments containing `{path}` |

Custom commands are launched directly with `Foundation.Process`. They never
pass through a shell, so folder names are not reinterpreted as shell commands.

## Which folder opens?

TermHere uses the first match:

```text
selected folder
    ↓
selected file's containing folder
    ↓
front Finder window
    ↓
home folder
```

## Build from source

Requirements:

- macOS 14 or newer
- Xcode command-line tools
- Swift 6.1 or newer

```bash
git clone https://github.com/jakerains/TermHere.git
cd TermHere
./script/build_and_run.sh
```

The script builds `dist/TermHere.app`, generates the icon, signs with an
available Apple Development identity—or ad-hoc signs when none is available—
and launches the real app bundle.

Useful development commands:

```bash
swift test
./script/build_and_run.sh --verify
./script/build_and_run.sh --logs
./script/build_and_run.sh --telemetry
```

The Codex desktop workspace also includes a project-local **Run** action.

## Privacy and permissions

TermHere asks Finder for one thing: the selected item or current window
location. It uses that path to launch your chosen terminal.

It does not:

- collect analytics;
- make network requests;
- inspect terminal contents;
- install a background process; or
- send your folder paths anywhere.

The app is intentionally distributed outside the Mac App Store. Release builds
use hardened runtime and the Apple Events entitlement required for Finder
Automation.

## Package a release

`package_release.sh` builds a universal Apple Silicon + Intel app and signs it
with a `Developer ID Application` certificate:

```bash
./script/package_release.sh
```

To notarize and staple the same build, provide a notary Keychain profile:

```bash
NOTARY_PROFILE="termhere-notary" ./script/package_release.sh
```

The final archive is written to `dist/TermHere.zip`. GitHub Actions runs the
test suite and produces an ad-hoc-signed CI artifact for every push and pull
request.

## Project notes

- [Architecture](./docs/ARCHITECTURE.md)
- [Launch image](./docs/images/termhere-launch.png)
- [Contributing](./CONTRIBUTING.md)
- [Security](./SECURITY.md)

## License

TermHere is available under the [MIT License](./LICENSE).
