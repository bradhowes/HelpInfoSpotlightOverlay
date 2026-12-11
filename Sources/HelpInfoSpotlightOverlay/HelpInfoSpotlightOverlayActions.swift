// Copyright © 2026 Brad Howes. All rights reserved.

/**
 Collection of actions available in a help spotlight info panel overlay.
 */
@MainActor
public struct HelpInfoSpotlightOverlayActions {
  /// Closes the spotlight flow and removes the overlay.
  public let dismiss: () -> Void
  /// Move to the previous item in `orderedIDs`. Skips over items that are not found in the collection of registered views.
  public let previous: () -> Void
  /// Move to the next item in `orderedIDs`. Skips over items that are not found in the collection of registered views.
  public let next: () -> Void

  /**
   Initialize new isntance.

   - parameter dismiss the closure to invoke when the dismiss button is tapped/clicked
   - parameter previous the closure to invoke when the previous button is tapped/clicked
   - parameter next the closure to invoke when the next buffer is tapped/clicked
   */
  public init(dismiss: @escaping () -> Void, previous: @escaping () -> Void, next: @escaping () -> Void) {
    self.dismiss = dismiss
    self.previous = previous
    self.next = next
  }
}
