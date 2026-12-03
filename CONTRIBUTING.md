# Contributing to Reqmir

## Getting started

1. Install the Xcode version and the simulator runtime listed in the
   [README](README.md#requirements).
2. Run `make doctor`. It shows which Xcode `make` picked, the Swift version, and the simulator
   devices `make test-ios` can use.

If `make test-ios` stops with `multiple devices matched`, you have two simulators with the
same name and OS. Delete one in Xcode (Window > Devices and Simulators) or with
`xcrun simctl delete <UDID>`.

## Before you open a pull request

Run `make format lint test test-ios build` (`make help` describes each target). CI runs the
equivalent checks on every pull request: `format-check` instead of `format`, and `build-app`
instead of `build`.

## Branches

Branch off `main` and name the branch by what it does:

- `feature/…` adds or changes behavior of the app or the libraries
- `fix/…` fixes a bug
- `chore/…` changes nothing a user sees: build settings, CI, tooling, documentation

## Pull requests

- Keep a pull request at about 400 changed lines (additions plus deletions). Do not count
  `project.pbxproj` or `Package.resolved`; nobody reviews them line by line. Going over is
  fine when the extra lines are tests. Say why under Review focus.
- Fill in the pull request template.
- Ask for review once CI is green.

## Commit messages

Write why the change was needed, not a list of what changed; the diff already shows that.
Use the imperative mood in the subject line ("Add …", "Fix …").

## Editing the Xcode project

Change `App/Reqmir.xcodeproj` through Xcode, not by editing `project.pbxproj` by hand. The app
sources and tests live in synchronized folders, so adding a file under `App/Reqmir/`,
`App/ReqmirTests/`, or `App/ReqmirUITests/` needs no project change.

One exception: Xcode writes the local package reference as a path that includes the name of
your checkout folder (for example `../../main`). It must stay `relativePath = ..;`, because
the folder name differs on CI. Fix that one line by hand if Xcode rewrites it.

## Updating tools

- **Xcode**: change `.xcode-version` and the Requirements in `README.md`. Check that the CI
  image (`runs-on` in `.github/workflows/ci.yml`) ships that version, and that the default
  simulator (`IOS_DEVICE` in the `Makefile`, also named in `CLAUDE.md`) exists
  for it, locally and on CI.
- **SwiftLint**: change the `exact:` version in `Tools/Package.swift`, run
  `DEVELOPER_DIR="$(scripts/developer-dir.sh)" swift package --package-path Tools update`
  (so the pinned Xcode resolves it), and commit `Tools/Package.resolved` with it.
  `make lint` refuses to run while `Package.resolved` is out of date.

## Using Claude Code

`.claude/settings.json` runs `make`, `swift`, `xcodebuild`, and `xcrun` outside the Claude Code
sandbox (CLAUDE.md explains why) but does not pre-approve them, so each call asks first.

Think before allowing one in your own `.claude/settings.local.json`. Even an exact rule such
as `"Bash(make test)"` runs the Makefile, scripts, and tests as they are at that moment, and a
session can edit those files from inside the sandbox; the rule turns that edit into code that
runs outside the sandbox without asking. A rule matches the whole command line, so
`make format lint test` needs a rule of its own. Never allow `Bash(make *)` or `Bash(swift *)`:
they also let a command line such as `make lint SWIFTLINT=...` or `swift run` run anything.
