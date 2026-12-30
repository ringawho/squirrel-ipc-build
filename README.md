# squirrel-ipc-build

Automated universal macOS (`arm64` + `x86_64`) builds of upstream [rime/squirrel](https://github.com/rime/squirrel) patched with a local `CFMessagePort` IPC server for fast, per-application `ascii_mode` query and switching.

Companion Emacs dynamic module: [ringawho/squirrel-input-mode](https://github.com/ringawho/squirrel-input-mode).

## Installation

### Homebrew Cask

```bash
brew tap ringawho/squirrel-ipc-build https://github.com/ringawho/squirrel-ipc-build
brew trust ringawho/squirrel-ipc-build
brew install --cask ringawho/squirrel-ipc-build/squirrel-ipc
```

To upgrade later:

```bash
brew upgrade --cask ringawho/squirrel-ipc-build/squirrel-ipc
```

> If you previously installed the official `squirrel-app` cask, uninstall it first with `brew uninstall --cask squirrel-app`.
> If macOS blocks the ad-hoc signed build, remove its quarantine attribute with:
> `sudo xattr -dr com.apple.quarantine "/Library/Input Methods/Squirrel.app"`

### Manual Installer

Download `Squirrel-<version>.pkg` from [GitHub Releases](https://github.com/ringawho/squirrel-ipc-build/releases) and install it:

```bash
sudo installer -pkg Squirrel-<version>.pkg -target /
```

## What the Patch Adds

[patches/cfmessageport-ipc.patch](patches/cfmessageport-ipc.patch) modifies only `sources/SquirrelApplicationDelegate.swift` and `sources/SquirrelInputController.swift` (no `project.pbxproj` changes) to expose a local Mach port (`im.rime.inputmethod.Squirrel.ipc`) with per-bundle-ID session isolation:

| Message ID | Request Payload | Reply (1 byte) |
| --- | --- | --- |
| `1` (`getAsciiMode`) | Optional UTF-8 bundle ID | `0x01` (ASCII), `0x00` (non-ASCII), `0xFF` (unavailable) |
| `2` (`setAsciiMode`) | Byte 0 (`0x01` / `0x00`) + optional UTF-8 bundle ID | Resulting state (`0x01` / `0x00` / `0xFF`) |
| `3` (`ping`) | Empty | `0x01` |

## Release Automation

The GitHub Actions workflow ([.github/workflows/build-squirrel.yml](.github/workflows/build-squirrel.yml)) follows upstream Squirrel's CI build scripts (`./action-build.sh package` with SwiftLint and universal `arm64 x86_64` binaries):

- **Weekly check**: Runs every Monday at `02:23 UTC`. If `rime/squirrel` has a newer release tag not yet released here, it builds the `.pkg`, publishes GitHub Release `v<version>`, and updates `Casks/squirrel-ipc.rb` on `main`.
- **Tag push (`v*`)**: Pushing a tag such as `v1.1.2` or `v1.1.2-1` builds upstream `1.1.2`, publishes the release, and updates the Cask.
- **Manual trigger (`workflow_dispatch`)**:
  - `squirrel_ref`: Upstream tag or ref (leave empty for the latest upstream release tag).
  - `publish_release`: Defaults to `false` (uploads the `.pkg` as a workflow artifact only). Set to `true` to also publish a GitHub Release and update `Casks/squirrel-ipc.rb`.
