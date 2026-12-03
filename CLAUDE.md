# Reqmir

Reqmir is a Mac app that shows the URLSession traffic of apps running in the iOS Simulator.
ReqmirKit is the library loaded into the target app that captures the traffic and sends it to
Reqmir; ReqmirProtocol is the wire format they share. Development is at an early stage: the
build, test, and CI groundwork is in place, but nothing user-facing works yet.

Read [CONTRIBUTING.md](CONTRIBUTING.md) for branches, pull requests, and commit messages.

## Commands

Run everything through `make`.

```sh
make doctor        # Xcode, Swift, and simulator devices in use
make build         # Swift package + Mac app
make test          # package tests on macOS
make test-ios      # package tests on the iOS simulator
make lint          # SwiftLint --strict
make format        # rewrite Swift files with swift-format
make format-check  # what CI runs instead of `make format`
```

After changing code, run `make format lint test test-ios build`. CI runs the equivalent
checks; see `.github/workflows/ci.yml`.

## Environment

- `make test-ios` defaults to `IOS_DEVICE="iPhone 18 Pro"` and `IOS_OS=latest`. When that
  device is missing, override `IOS_DEVICE` (and `IOS_OS` if needed) on the command line.
- SwiftPM and `xcodebuild` start their own `sandbox-exec` to compile package manifests, which
  fails inside the Claude Code sandbox (`sandbox_apply: Operation not permitted`). That is why
  `.claude/settings.json` excludes `make`, `swift`, `xcodebuild`, and `xcrun` from the sandbox.
  The exclusion only applies to a bare command: piping (`make test | tail`), redirecting, or
  prefixing `cd …` keeps the whole call sandboxed and brings the error back. Use
  `make -C <dir> <target>` instead of `cd`, and read long output after the run.
- Because those commands run outside the sandbox, `.claude/settings.json` pre-approves none of
  them, so expect a prompt for each call. See
  CONTRIBUTING.md, "Using Claude Code", before changing what is allowed.

## Do not

- Run `xcode-select -s`. `make` exports `DEVELOPER_DIR` for the Xcode whose version matches
  `.xcode-version` (`scripts/developer-dir.sh`).
- Add `--disable-sandbox` to the Makefile to get around the sandbox. It would also turn off
  manifest sandboxing for people and CI.
- Edit `project.pbxproj` by hand. Ask the user to make project changes in Xcode. Adding or
  removing files inside `App/Reqmir/`, `App/ReqmirTests/`, or `App/ReqmirUITests/` needs no
  project change (synchronized folders). The one hand edit allowed is restoring
  `relativePath = ..;` (see CONTRIBUTING.md, "Editing the Xcode project").
- Add external dependencies to ReqmirKit or ReqmirProtocol. They are loaded into other
  people's apps. Tooling dependencies go in `Tools/Package.swift`.
- Disable a SwiftLint rule without a comment in `.swiftlint.yml` saying why. `.swift-format`
  is JSON and cannot hold comments, so give the reason for changing it in the commit message.

## Layout

```
App/                 Mac app (Xcode project, synchronized folders). Its test targets,
                     ReqmirTests and ReqmirUITests, are templates that make and CI do not run
Sources/
  ReqmirProtocol/    wire format shared by the app and ReqmirKit
  ReqmirKit/         library loaded into the target app
Tests/               Swift Testing tests for the package
Tools/               pinned SwiftLint (kept out of the root package)
scripts/             helper scripts used by the Makefile
```
