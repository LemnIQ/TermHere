<div align="center">
  <img src="./docs/images/termhere-icon.png" width="124" alt="TermHere app icon">

  <h1>TermHere</h1>

  <p><strong>One click from Finder to your terminal.</strong></p>

  <p>
    <a href="https://github.com/LemnIQ/TermHere/releases/latest/download/TermHere.dmg"><strong>Download TermHere for Mac (.dmg)</strong></a>
    · <a href="https://github.com/LemnIQ/TermHere/releases/latest/download/TermHere.zip">ZIP alternative</a>
    · <a href="https://github.com/LemnIQ/TermHere/releases/tag/v0.1.10">0.1.10 release notes</a>
  </p>
  <p>Apple silicon and Intel · macOS 14 or later · Developer ID signed · Apple notarized</p>

  <p>
    <a href="https://github.com/LemnIQ/TermHere/actions/workflows/build.yml">
      <img src="https://github.com/LemnIQ/TermHere/actions/workflows/build.yml/badge.svg" alt="Build status">
    </a>
    <img src="https://img.shields.io/badge/macOS-14%2B-111111?logo=apple" alt="macOS 14 or newer">
    <img src="https://img.shields.io/badge/Swift-6.1-F05138?logo=swift&logoColor=white" alt="Swift 6.1">
    <a href="./LICENSE">
      <img src="https://img.shields.io/badge/license-MIT-16A34A" alt="MIT license">
    </a>
  </p>
</div>

Click the round button in Finder to open your selected folder in your
preferred terminal. Select a file to open its containing folder, or leave
the selection empty to use the front Finder window. With no selection
and no Finder window, TermHere opens your home folder.

TermHere quits after launching your terminal. It runs without a menu bar
item, background helper, or Finder extension.

<p align="center">
  <img src="./docs/images/termhere-onboarding.png" width="780" alt="TermHere setup with Warp selected alongside Terminal, Other terminal app, and Custom command">
</p>

## Set it up

1. [Download the DMG](https://github.com/LemnIQ/TermHere/releases/latest/download/TermHere.dmg)
   and open it. Drag **TermHere** onto **Applications**, then eject the disk image.
2. Open TermHere from Applications, choose a terminal, and click **Continue**.
3. Click **Test now**. Allow Finder Automation if macOS asks, then check
   that your terminal opened in the expected folder.
4. Continue to **Finder button** and click **Add to Finder**. Wait for
   file transfers to finish before confirming **Set Up & Relaunch Finder**.
5. Click **Finish Setup** to save your terminal.

**Option-click the round button** to reopen settings. Use **Save & Close**
to keep terminal changes. Closing the window discards unsaved edits.
Toolbar changes take effect as soon as you confirm them.

## Manage the Finder button

TermHere creates a Finder alias called **TermHere Glass** in
`~/Applications`. Keep the app and alias in place. Open **Finder button**
in settings to manage the shortcut.

| Action | What happens |
| --- | --- |
| **Repair Finder Button** | Refreshes the icon, recreates a missing alias, and combines duplicate TermHere buttons into one. |
| **Remove from Finder** | Unpins the button and keeps the alias and saved terminal settings. |
| **Manual setup → Show Shortcut** | Reveals the alias so you can place it yourself. |

Automatic placement uses undocumented Finder preferences that can vary
between macOS versions. TermHere backs up the toolbar layout in
`~/Library/Application Support/TermHere/Toolbar Backups` before changing it.

If automatic placement is unavailable, choose **Manual setup → Show Shortcut**.
Hold **Command** and drag the alias into Finder’s toolbar. Release when
the green plus appears. You can also use **Show App** to pin the app directly.
Command-drag a button off the toolbar to remove it.

## Update TermHere

Option-click the shortcut and choose **Check for Updates…** in the sidebar.
If an update is available, choose **View Release** and download the DMG.
Quit TermHere, open the DMG, and drag **TermHere** onto **Applications**.
Choose **Replace** when prompted, then eject the disk image. Your saved
terminal stays in place. If you pinned the app directly in an older version, choose
**Repair Finder Button** to switch to the round alias.

## Terminal support

| Terminal | How TermHere opens it |
| --- | --- |
| **Terminal** | Native macOS application handoff |
| **Warp** | New tab or new window through Warp’s URI scheme |
| **iTerm2** | Native macOS application handoff |
| **Ghostty** | Native macOS application handoff |
| **Other terminal app** | Pick any app that accepts an opened folder |
| **Custom command** | Pick an executable and supply arguments containing `{path}` |

For **Custom command**, enter one argument per line. TermHere replaces
`{path}` with the folder path and starts the executable directly with
`Foundation.Process`. You don't need to quote paths containing spaces.
TermHere catches immediate command failures. For commands still running
after 250 ms, it reports that the command started.

## Privacy and permissions

TermHere uses Apple Events to ask Finder for the selection or front folder.
If permission is denied, enable Finder access for TermHere in **System
Settings → Privacy & Security → Automation**.

TermHere contacts GitHub only when you check for updates. The request
contains no Finder paths or preferences. TermHere collects no analytics and
adds no login item. Local toolbar backups may contain paths to pinned items.

## Build from source

- macOS 14 or newer
- Xcode command-line tools
- Swift 6.1 or newer

```bash
git clone https://github.com/LemnIQ/TermHere.git
cd TermHere
./script/build_and_run.sh
```

The script builds `dist/TermHere.app`, generates both icons, and launches
the app. It uses an Apple Development identity when available and falls
back to ad hoc signing. Run `open -n dist/TermHere.app --args --settings`
to open settings directly. Automatic toolbar installation requires a copy
in `/Applications` or `~/Applications`.

### Development commands

```bash
swift test
./script/build_and_run.sh --verify
./script/build_and_run.sh --logs
./script/build_and_run.sh --telemetry
```

## Package a release

`package_release.sh` builds a universal Apple Silicon + Intel app and signs it
with a `Developer ID Application` certificate.

```bash
./script/package_release.sh
```

To notarize and staple the same build, use your own notary Keychain profile.

```bash
NOTARY_PROFILE="termhere-notary" ./script/package_release.sh
```

To package the notarized app in `dist/TermHere.zip` as a disk image, install
[uv](https://docs.astral.sh/uv/) for `uvx` and run the following on macOS.

```bash
NOTARY_PROFILE="termhere-notary" ./script/package_dmg.sh dist/TermHere.zip
```

The script builds the Finder layout, checks the Applications shortcut and
a copy of the app, then signs and notarizes `dist/TermHere-<version>.dmg`.
Publish the disk image as `TermHere.dmg` and the archive as `TermHere.zip`
so the download links above work across releases.

GitHub Actions runs the tests and produces an ad hoc signed build for CI.

## Project notes

- [Architecture](./docs/ARCHITECTURE.md)
- [Contributing](./CONTRIBUTING.md)
- [Security](./SECURITY.md)

## License

TermHere is available under the [MIT License](./LICENSE).
