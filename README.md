# Workout-Vision-App

SquatTracker is a prototype iPhone app that films a squat with the front camera, tracks the body with Apple's Vision
framework and draws the skeleton over the live preview, working toward judging squat depth from the knee angle.
Everything runs on the device: no account, no server, nothing uploaded.

## Getting it running locally

**Prerequisites:** a Mac with Xcode (checked with Xcode 26.2) and an iPhone. The Simulator has no camera, so the app
only does something useful on a device. No iOS deployment target is set yet.

There is no Xcode project in the repo yet, so for now:

1. In Xcode, create an iOS App project with the SwiftUI interface.
2. Remove the generated app and `ContentView.swift` files, and add this repo's `.swift` files to the app target.
3. In the target's Info settings, add `NSCameraUsageDescription` (Privacy - Camera Usage Description). Without it the
   system terminates the app when it asks for the camera.
4. Run it on your iPhone.

**Known issue:** it doesn't compile yet. `CameraManager.swift` reads main-actor state from the camera queue; see
[CLAUDE.md](CLAUDE.md) › Gotchas.

To type-check the files without an Xcode project:

```bash
xcrun --sdk iphonesimulator swiftc -typecheck -target arm64-apple-ios17.0-simulator *.swift
```

## Directory layout

```text
app.swift                  app entry point (SquatTrackerApp)
ContentView.swift          camera screen: preview, settings and record buttons
CameraManager.swift        camera capture, Vision body-pose detection, knee angle, recording
CameraPreviewView.swift    live preview with the skeleton overlay
TrackingLibrary.swift      the pose-tracking libraries compared in the app (only Apple Vision is wired up)
TrackingOptionsView.swift  sheet listing those libraries
```

## Working with Claude Code

This project is set up for [Claude Code](https://code.claude.com/docs). [CLAUDE.md](CLAUDE.md) holds the rules
Claude follows here; [CONTRIBUTING.md](CONTRIBUTING.md) describes the same workflow for people.

**Skills** (run with `/<name>`, or Claude runs them when they apply):
- `/update-changelog`: the dev runs it before a production deploy to write the release notes in CHANGELOG.md.
- `/update-readme`: checks this README against the code and fixes what drifted.
- `/update-claude-md`: keeps CLAUDE.md accurate; `/update-claude-md deep` audits it thoroughly.
- `/update-contributing`: keeps CONTRIBUTING.md in step with the workflow.

**Agents** (Claude runs them before opening a pull request):
- `code-reviewer`: correctness bugs, regressions, CLAUDE.md conventions and the git workflow, on every pull request.
- `security-auditor`: security problems when a change touches the camera, recording or Vision code, or adds
  dependencies or network access.
- `docs-reviewer`: README.md, CLAUDE.md and the agents' project notes against the change.
- `test-engineer`: tests for changed logic; until there is a test target it proposes one instead.
- `accessibility-auditor` and `design-reviewer`: WCAG and design checks in the running app through the browser, so
  they apply only to a web build.
- `workstream-builder`: builds one part of a large change in its own worktree.

**Rules:** `.claude/rules/` holds `swift.md` (naming, concurrency, camera permission and Vision coordinates) and
`swiftui-accessibility.md` (labels, control sizes, Dynamic Type, Reduce Motion), which load with Swift files, and
`git-workflow.md`, the full git workflow, which loads in every session.

**Hooks:** a git guard blocks the git and gh commands the workflow never allows (merging into `develop` or `main`,
force pushes, discarding uncommitted work, editing CHANGELOG.md outside a release branch, …).

## License

MIT: see [LICENSE](LICENSE).
