---
paths:
  - "**/*.swift"
---
# SwiftUI accessibility

The managed conventions block's WCAG rules still apply; these are their iOS form.

- Every control has a name VoiceOver reads: `accessibilityLabel(_:)` on icon-only and shape-only buttons, and
  `accessibilityValue(_:)` for state such as recording on or off.
  Source: https://developer.apple.com/documentation/swiftui/accessibility-fundamentals (checked 2026-12-03)
- Describe the interface for VoiceOver, label elements for Voice Control, and offer on-screen alternatives to
  gestures (a tap target, not only a swipe).
  Source: https://developer.apple.com/design/human-interface-guidelines/accessibility (checked 2026-12-03)
- Controls are 44×44 pt by default on iOS and never smaller than 28×28 pt. Leave about 12 pt around elements with a
  bezel and about 24 pt around those without one.
  Source: https://developer.apple.com/design/human-interface-guidelines/accessibility (checked 2026-12-03)
- Let text grow to at least 200%: adopt Dynamic Type through text styles (`.font(.headline)`, `.font(.caption)`)
  instead of fixed point sizes.
  Source: https://developer.apple.com/design/human-interface-guidelines/accessibility (checked 2026-12-03)
- With Reduce Motion on, cut automatic and repeating animation (zooming, scaling, peripheral motion), replace
  movement along an axis with a fade, and don't animate into or out of a blur.
  Source: https://developer.apple.com/design/human-interface-guidelines/accessibility (checked 2026-12-03)
