# Security

## Reporting a vulnerability

Please use GitHub’s private vulnerability reporting for this repository rather
than opening a public issue with exploit details.

Include:

- the affected TermHere version or commit;
- the macOS version;
- reproduction steps;
- the expected and observed behavior; and
- any relevant crash or permission logs with personal paths redacted.

## Security model

TermHere runs on demand without a Finder extension. When you confirm a
toolbar change, it backs up Finder’s toolbar configuration locally under
`~/Library/Application Support/TermHere/Toolbar Backups`. These files may
include paths to pinned items. Manual setup does not edit Finder preferences.

Only the manual update check requests public release metadata from GitHub.
It sends no Finder paths or preferences and opens a fixed release page
only when requested. TermHere never downloads or executes update files.

It uses Apple Events to ask Finder for the selected or
current folder, then opens a user-selected terminal.

Custom command arguments are passed directly to `Foundation.Process`; they are
not evaluated by a shell.
