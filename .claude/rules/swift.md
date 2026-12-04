---
paths:
  - "**/*.swift"
---
# Swift

## Naming
- Aim for clarity at the point of use; prefer clarity to brevity. Omit needless words, and avoid abbreviations that
  aren't standard terms of art.
  Source: https://www.swift.org/documentation/api-design-guidelines/ (checked 2026-12-03)
- Types and protocols are UpperCamelCase; everything else is lowerCamelCase.
  Source: https://www.swift.org/documentation/api-design-guidelines/ (checked 2026-12-03)
- Booleans read as assertions about the receiver (`isRecording`). Side-effect-free members are noun phrases;
  side-effecting ones are imperative verbs (`startRecording()`). Mutating/nonmutating pairs: `sort()` / `sorted()`.
  Source: https://www.swift.org/documentation/api-design-guidelines/ (checked 2026-12-03)
- Name variables and parameters by their role, not their type.
  Source: https://www.swift.org/documentation/api-design-guidelines/ (checked 2026-12-03)

## Concurrency
- `@MainActor` on a class puts all access to its properties on the main actor. Code outside it, such as a
  `nonisolated` capture-delegate method on `VideoOutputQueue`, must not read them synchronously: hop with
  `Task { @MainActor in … }`, or keep the state the frame path needs outside the actor.
  Source: https://docs.swift.org/swift-book/documentation/the-swift-programming-language/concurrency/ (checked 2026-12-03)
- Reach an actor's state from outside with `await`; an actor lets one task at a time touch its mutable state.
  Source: https://docs.swift.org/swift-book/documentation/the-swift-programming-language/concurrency/ (checked 2026-12-03)
- Only values that are safe to share cross concurrency domains (`Sendable`); don't share an unsynchronized class with
  mutable properties.
  Source: https://docs.swift.org/swift-book/documentation/the-swift-programming-language/concurrency/ (checked 2026-12-03)

## Camera and Vision
- Check `AVCaptureDevice.authorizationStatus(for: .video)` before configuring the session; call
  `requestAccess(for: .video)` only when it is `.notDetermined`, and only when the camera feature is used.
  Source: https://developer.apple.com/documentation/avfoundation/requesting-authorization-to-capture-and-save-media (checked 2026-12-03)
- Info.plist needs `NSCameraUsageDescription`; saving video to Photos needs `NSPhotoLibraryAddUsageDescription`
  (add only) or `NSPhotoLibraryUsageDescription` (`PHPhotoLibrary` read and write). Without it the app is terminated.
  Source: https://developer.apple.com/documentation/avfoundation/requesting-authorization-to-capture-and-save-media (checked 2026-12-03)
- `AVCaptureSession.startRunning()` blocks until the session runs or fails: call it off the main thread. Failures
  arrive as `AVCaptureSession.runtimeErrorNotification`.
  Source: https://developer.apple.com/documentation/avfoundation/avcapturesession/startrunning() (checked 2026-12-03)
- Body-pose points are normalized (0–1) with the origin at the bottom-left: convert before drawing
  (`VNImagePointForNormalizedPoint` for image coordinates). A point with confidence 0 is invalid.
  Source: https://developer.apple.com/documentation/vision/detecting-human-body-poses-in-images (checked 2026-12-03)
