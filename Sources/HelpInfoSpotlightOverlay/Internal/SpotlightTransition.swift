// Copyright © 2026 Brad Howes. All rights reserved.

import SwiftUI

/**
 Pure functions used to blend the spotlight and info card between help items while an animated move is in flight. Kept
 separate from the views so that they can be unit tested.
 */
enum SpotlightTransition {

  /**
   Obtain the progress of a move between help items, using the same spring that drives the animated `scrollTo` so that the
   overlay and the scrolled content stay in sync.

   - parameter elapsed: the amount of time since the move started
   - parameter duration: the animation duration of the move
   - returns: value from 0 to 1 (springs may overshoot slightly). Returns 1 once the spring has settled, or if `duration` is
   not positive.
   */
  static func progress(elapsed: TimeInterval, duration: TimeInterval) -> Double {
    guard duration > 0 else { return 1.0 }
    let spring = Spring.smooth(duration: duration)
    return elapsed >= spring.settlingDuration ? 1.0 : spring.value(target: 1.0, time: max(elapsed, 0))
  }
}

extension CGFloat {
  func interpolated(to other: CGFloat, fraction: Double) -> CGFloat { self + (other - self) * fraction }
}

extension CGPoint {
  func interpolated(to other: CGPoint, fraction: Double) -> CGPoint {
    .init(x: x.interpolated(to: other.x, fraction: fraction), y: y.interpolated(to: other.y, fraction: fraction))
  }
}

extension CGRect {
  func interpolated(to other: CGRect, fraction: Double) -> CGRect {
    .init(
      x: minX.interpolated(to: other.minX, fraction: fraction),
      y: minY.interpolated(to: other.minY, fraction: fraction),
      width: width.interpolated(to: other.width, fraction: fraction),
      height: height.interpolated(to: other.height, fraction: fraction)
    )
  }
}
