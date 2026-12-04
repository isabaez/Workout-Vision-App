# Workout-Vision-App — working agreements

SquatTracker: an iOS app (SwiftUI, AVFoundation, Apple Vision) that films a squat with the front camera, draws the
detected skeleton over the preview and works out the knee angle to judge depth. Early prototype: the Swift files sit at
the repo root with no Xcode project, so it runs only once they're in an iOS app target. No server, no ports.
README.md is the product doc: read the section for the area you are touching before changing it.

## Commands

```bash
xcrun --sdk iphonesimulator swiftc -typecheck -target arm64-apple-ios17.0-simulator *.swift   # type-checks every Swift file without an Xcode project
```

- Needs Xcode and its iOS Simulator SDK; no network. It fails today (see Gotchas). The iOS 17 target is this
  check's choice: no deployment target is set anywhere yet.
- No build, test or lint commands until the Xcode project lands; add the `xcodebuild` build and test lines then.

<!-- init-project:git-workflow v3 — managed by /init-project; re-sync replaces everything up to the end marker, so put project notes below it -->
## Git workflow

The full rules are in `.claude/rules/git-workflow.md`, which loads in every session; CONTRIBUTING.md describes the
same workflow for people. A hook (`.claude/hooks/git-guard.py`) blocks the commands the workflow never allows.

| Branch | Holds | Rules for Claude |
|---|---|---|
| `main` (or `master`) | Production | Never branch from it, open a PR into it, merge into it or push to it. The dev deploys by merging `develop` in a PR titled exactly `[ production deploy ]`. |
| `develop` | Reviewed work waiting for production; the base for all work | Cut every branch from an up-to-date `origin/develop` and open every PR into it. Never merge into it, commit on it or push to it. |
| `beta` (or `deploy`) | Features in review, merged together for QA | Merge a branch into it only when the dev asks. Never branch from it, merge it anywhere, or open a PR from or into it. |

- **Ask first:** show the exact command and wait for the dev's yes before any git or gh command that changes
  something (commit, push, pull, merge, switch, branches, worktrees, issues, PRs). Read-only commands run freely.
- **Issues:** every feature and fix has one; always ask before creating an issue or linking work to one.
- **Branches:** `feature/<issue>-<short-description>` or `fix/<issue>-<short-description>` from `origin/develop`;
  sub-branches `<branch>--<part>`. Catch up by merging `origin/develop` in; never rebase or force-push pushed work.
- **Pull requests:** into `develop`, body starting `Closes #<issue>`; run the project agents first. No changelog
  bullet: the dev writes the release notes with `/update-changelog`. The dev reviews and merges.
- **Always:** never stash, discard or reset uncommitted work; delete a branch only when the dev approves; never
  commit secrets; in a public repo keep personal and sensitive data out of files, commits, issues and PRs.
<!-- /init-project:git-workflow -->

### Branches in this project

- Production `main`, QA `beta`. Nothing to restart after a QA merge: the app runs from Xcode on a device or the
  Simulator.
- The prototype was committed straight to `main` (2026-12-03) before `develop` existed; everything since goes through
  PRs into `develop`.

<!-- init-project:changelog v2 — managed by /init-project; re-sync replaces everything up to the end marker, so put project notes below it -->
## Changelog

`CHANGELOG.md` follows Keep a Changelog: `## [Unreleased]`, then releases `## [YYYY-MM-DD]` (the day the
`[ production deploy ]` merge reached production), newest first, each with `### Added`, `### Changed`, `### Removed`,
`### Fixed`, `### Security` in that order, only the ones that have bullets.
- **Only the dev writes it**, with `/update-changelog` before a production deploy: it cuts `changelog/<date>` from
  an up-to-date develop, writes a bullet for everything merged since the last release under `## [<date>]`, and opens
  a PR into develop. Claude never edits CHANGELOG.md or runs that skill on its own, and pull requests need no
  bullet. A hook blocks edits and commits of CHANGELOG.md outside a `changelog/` branch, so it is never changed on a
  feature branch, develop, production or the QA branch.
- One user-visible change per bullet, the reason in the wording, the issue at the end: "Export file names include
  the date, so exports from different days don't overwrite each other (#5)". Never invent a reason: ask the dev, and
  if there is none, state just the change. A correction to a release is a new bullet in the next one.
- Check it with `python3 .claude/skills/update-changelog/scripts/changelog.py lint CHANGELOG.md` from the repo root
  (`normalize --write` tidies it).
<!-- /init-project:changelog -->

## Architecture

- `app.swift`: `@main struct SquatTrackerApp` shows `ContentView`.
- `ContentView.swift`: full-screen `CameraPreviewView`, a settings button (opens `TrackingOptionsView` as a sheet) and
  a record button. It owns the `CameraManager` (`@StateObject`) and asks for camera access `onAppear`.
- `CameraManager.swift` (`@MainActor`, `ObservableObject`): an `AVCaptureSession` on the front wide-angle camera, an
  `AVCaptureVideoDataOutput` that hands frames to `captureOutput` on `VideoOutputQueue`, and an
  `AVCaptureMovieFileOutput` for recording. Each frame runs `VNDetectHumanBodyPoseRequest`; joints with confidence
  above 0.5 are published as `bodyPoints`, and `analyzeSquatForm` computes the left hip–knee–ankle angle and prints it.
- `CameraPreviewView.swift`: a `UIViewRepresentable` around `VideoPreviewView`, whose layer is an
  `AVCaptureVideoPreviewLayer`; `draw(_:)` paints the joints and the leg and torso lines from `bodyPoints`.
- `TrackingLibrary.swift`: five pose libraries with a description, pros, cons and a recommendation each;
  `TrackingOptionsView` lists them and sets `currentTrackingLibrary` on tap. Only `.appleVision` does anything.
- State lives in memory only. Recordings go to a temporary `.mov`; saving to Photos is a TODO. No network.

## Recipes

### Add a form check (for example back angle)
1. In `CameraManager.analyzeSquatForm`, read the joints it needs from `points` (`VNHumanBodyPoseObservation.JointName`).
2. Compute angles with `calculateAngle(point1:vertex:point2:)`.
3. Publish the result as a `@Published` property instead of `print`, and show it in `ContentView`'s overlay.
4. New lines on the skeleton: add `drawConnection` calls in `VideoPreviewView.draw(_:)`.

### Add a tracking library
1. Add a case to `TrackingLibrary` and cover it in `description`, `pros`, `cons` and `recommendation`.
2. Wire it into `CameraManager.captureOutput`, which returns early for anything but `.appleVision`.
3. A third-party SDK would be the first dependency: ask the dev, and add it through the Xcode project.

### Change the overlay's look
- Colour, line width and joint size are set in `VideoPreviewView.draw(_:)` (`UIColor.green`, 3 pt lines, 10 pt dots).

<!-- init-project:conventions v1 — managed by /init-project; re-sync replaces everything up to the end marker, so put project notes below it -->
## Code conventions and accessibility

These apply to new and changed code; existing code is brought in line through its refactor issue, not in passing.
Stack-specific practice from the official docs is in `.claude/rules/`, which loads with the files it covers.
- **Names:** descriptive, not verbose. No single-letter names, loop counters and callback parameters included
  (`index`, `event`, `error`).
- **CSS:** BEM with descriptive block names (`savings-card__total--negative`); never style by id. Style state through
  its semantic attribute when one exists (`[aria-expanded="true"]`, `[aria-current]`, `:disabled`), else a modifier.
- **JS hooks:** prefer the framework's refs. When a script has to find an element, use a `js-` prefixed class
  (`js-period-toggle`) that is never styled; never hook onto a styling class.
- **Accessibility (WCAG 2.2 AA):** native elements first; everything works by keyboard alone, in a logical order,
  with a visible focus indicator and no traps; every control has an accessible name; text contrast 4.5:1 (3:1 for
  large text and UI parts); colour is never the only signal; respect `prefers-reduced-motion`; targets ≥ 24×24 px.
- **Legibility:** body text 16px or more, set in `rem`; line-height 1.5 or more; lines of about 80 characters at
  most; layouts survive 200% zoom and a 320px-wide viewport.
- **Helpers:** reuse the project's accessibility helpers (listed below). When a pattern repeats (visually hidden
  text, skip link, focus management, live announcements), add a helper instead of a one-off.
<!-- /init-project:conventions -->

### Conventions in this project

- There is no web code, so the block's CSS, JS-hook and px/rem rules don't apply. Names and accessibility apply in
  their Swift and SwiftUI form: `.claude/rules/swift.md` and `.claude/rules/swiftui-accessibility.md`.
- No dependencies and no logging framework: errors are `print`ed.

### Accessibility in this project

- No accessibility helpers yet. The settings button (`gearshape.fill`) and the record button (a bare `Circle`) have
  no `accessibilityLabel`, and recording state is shown by colour and shape only.

<!-- init-project:agents v2 — managed by /init-project; re-sync replaces everything up to the end marker, so put project notes below it -->
## Agents

Project agents live in `.claude/agents/`. Before opening or updating a PR, run the ones this project has that apply,
giving each the absolute path of the checkout or worktree. `test-engineer` goes first, alone; then the rest in one
message, except `design-reviewer`, which starts after `accessibility-auditor` returns (they share the browser).
- `test-engineer`: logic changed without matching tests. `code-reviewer`: always.
- `security-auditor`: the diff touches an area its "This project" section lists, or adds dependencies, endpoints,
  file or network access, or secret handling.
- `accessibility-auditor`, then `design-reviewer`: UI files changed.
- `docs-reviewer`: behaviour, commands, config, env vars or ports changed; it also checks CONTRIBUTING.md, the README's
  Claude section, that the PR body gives the reason and that CHANGELOG.md is untouched. `workstream-builder`: one
  sub-branch, in a worktree Claude made.
Fix each finding or list it as deferred in the PR body. Prefer these agents over the built-in `/code-review` and
`/security-review`: they know this project.
<!-- /init-project:agents -->

## Deployment

Not shipped anywhere: no Xcode project, signing, TestFlight or App Store setup. A `[ production deploy ]` merge into
`main` only marks a release.

## Gotchas

- **It doesn't compile yet.** `captureOutput` is `nonisolated` and runs on `VideoOutputQueue`, but reads the
  main-actor properties `currentTrackingLibrary` and `bodyPoseRequest`: errors in Swift 5 and Swift 6 mode. The
  `Task.detached` that calls `captureSession.startRunning()` is a warning in Swift 5 and an error in Swift 6.
- **No Info.plist.** Without `NSCameraUsageDescription` the system terminates the app when it asks for the camera;
  saving recordings to Photos will also need `NSPhotoLibraryAddUsageDescription`.
- **The overlay isn't aligned to the camera yet.** `VNImageRequestHandler` gets no orientation, and `draw(_:)` scales
  normalized points to the whole view with no front-camera mirroring or `resizeAspectFill` crop correction (not yet
  checked on a device).
- **Temporary recordings are never deleted**: each one stays in the app's temporary directory.
