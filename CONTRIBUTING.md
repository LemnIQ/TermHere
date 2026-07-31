# Contributing to TermHere

TermHere should stay small, native, and on demand. Changes should preserve its
launch → open folder → quit lifecycle unless a proposal explicitly makes the
case for a different product boundary.

## Local workflow

```bash
git clone https://github.com/jakerains/TermHere.git
cd TermHere
swift test
./script/build_and_run.sh
```

Before opening a pull request:

```bash
swift test
git diff --check
```

Please include:

- what changed and why;
- the terminal or Finder behavior affected;
- macOS version and terminal version used for manual testing; and
- screenshots for visible interface changes.

## Terminal integrations

Prefer native application handoff or a terminal’s documented public URL/CLI
contract. Do not build command strings for a shell. Custom paths must remain
structured arguments passed directly to `Foundation.Process`.

## Privacy

New integrations must not collect, transmit, or persist folder paths beyond
what is needed to perform the launch action.
