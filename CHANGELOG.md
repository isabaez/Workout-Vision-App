# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); releases are named by the date they reached production,
and each entry says why the change was made.

## [Unreleased]

## [2026-12-03]

### Added

- SwiftUI prototype of SquatTracker, an on-device squat tracker: the source files only, with no Xcode project yet (de3bf34)
- Front-camera capture with a live full-screen preview (de3bf34)
- Apple Vision body-pose detection on each frame, drawing the joints and the leg and torso lines over the preview (de3bf34)
- Knee angle from hip, knee and ankle, printed to the console for now, as the first step toward judging squat depth (de3bf34)
- Recording to a temporary video file, and a settings sheet comparing five pose-tracking libraries, of which only Apple Vision is wired up (de3bf34)
