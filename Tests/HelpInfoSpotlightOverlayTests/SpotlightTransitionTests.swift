// Copyright © 2026 Brad Howes. All rights reserved.

import SwiftUI
import Testing
@testable import HelpInfoSpotlightOverlay

@Suite("Spotlight transition")
struct SpotlightTransitionTests {
  let duration: TimeInterval = 0.65

  @Test func progressStartsAtZero() {
    #expect(SpotlightTransition.progress(elapsed: 0, duration: duration) == 0)
  }

  @Test func progressBeforeStartIsZero() {
    #expect(SpotlightTransition.progress(elapsed: -1, duration: duration) == 0)
  }

  @Test func progressIsOneAfterSettling() {
    let settling = Spring.smooth(duration: duration).settlingDuration
    #expect(SpotlightTransition.progress(elapsed: settling, duration: duration) == 1)
    #expect(SpotlightTransition.progress(elapsed: settling + 10, duration: duration) == 1)
  }

  @Test func progressIsBetweenEndpointsMidway() {
    let value = SpotlightTransition.progress(elapsed: duration / 2, duration: duration)
    #expect(value > 0 && value < 1)
  }

  @Test func progressIncreasesOverTime() {
    let early = SpotlightTransition.progress(elapsed: duration * 0.1, duration: duration)
    let later = SpotlightTransition.progress(elapsed: duration * 0.5, duration: duration)
    #expect(early < later)
  }

  @Test func progressMatchesSpring() {
    // The overlay must follow the same curve as the `.smooth(duration:)` animation used for `scrollTo`.
    let elapsed = duration * 0.3
    let expected = Spring.smooth(duration: duration).value(target: 1.0, time: elapsed)
    #expect(SpotlightTransition.progress(elapsed: elapsed, duration: duration) == expected)
  }

  @Test(arguments: [0.0, -0.5])
  func progressIsCompleteWithoutDuration(duration: TimeInterval) {
    #expect(SpotlightTransition.progress(elapsed: 0, duration: duration) == 1)
  }

  @Test func interpolatesScalars() {
    #expect(CGFloat(10).interpolated(to: 20, fraction: 0) == 10)
    #expect(CGFloat(10).interpolated(to: 20, fraction: 0.25) == 12.5)
    #expect(CGFloat(10).interpolated(to: 20, fraction: 1) == 20)
  }

  @Test func interpolatesPoints() {
    let from = CGPoint(x: 0, y: 100)
    let to = CGPoint(x: 100, y: 0)
    #expect(from.interpolated(to: to, fraction: 0) == from)
    #expect(from.interpolated(to: to, fraction: 0.5) == CGPoint(x: 50, y: 50))
    #expect(from.interpolated(to: to, fraction: 1) == to)
  }

  @Test func interpolatesRects() {
    let from = CGRect(x: 0, y: 0, width: 10, height: 20)
    let to = CGRect(x: 100, y: 200, width: 30, height: 40)
    #expect(from.interpolated(to: to, fraction: 0) == from)
    #expect(from.interpolated(to: to, fraction: 0.5) == CGRect(x: 50, y: 100, width: 20, height: 30))
    #expect(from.interpolated(to: to, fraction: 1) == to)
  }

  @Test func interpolationExtrapolatesOnOvershoot() {
    // Springs may overshoot slightly past 1; interpolation must follow rather than clamp.
    #expect(CGFloat(0).interpolated(to: 100, fraction: 1.125) == 112.5)
  }
}
