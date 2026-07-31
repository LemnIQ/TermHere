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

TermHere is a direct-download macOS utility with no network client and no
background service. It uses Apple Events to ask Finder for the selected or
current folder, then opens a user-selected terminal.

Custom command arguments are passed directly to `Foundation.Process`; they are
not evaluated by a shell.
