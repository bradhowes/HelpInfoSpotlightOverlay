// Copyright © 2026 Brad Howes. All rights reserved.

import SwiftUI

/**
 View that shows the spotlight overlay mask and the information card with text about the item in the spotlight.
 */
struct SpotlightOverlay<ID: Hashable, Overlay: View>: View {
  typealias AnchorMap = IDAnchorPreferenceKey<ID>.Value

  /**
   State of an in-flight move from one help item to another. While a move is active, the spotlight and info card are drawn at
   a blend between where they were when the move started and the *live* location of the new item. Since the new item's
   location is resolved from its anchor on every frame, the overlay tracks it while an animated `scrollTo` is moving it,
   and arrives at its final location at the same moment the scroll finishes (both use the same spring).
   */
  private struct Transition {
    let startTime: Date
    let fromSpotlight: CGRect
    let fromCard: CGPoint
  }

  @Binding private var selection: ID?
  @State private var transition: Transition?
  @State private var panelSize: CGSize = .zero

  private let animationNamespace: Namespace.ID
  private let config: HelpInfoOverlayConfig<ID, Overlay>
  private let anchors: AnchorMap
  private let geometryProxy: GeometryProxy
  private let scrollViewProxy: ScrollViewProxy?
  private let selected: ID
  private let anchor: Anchor<CGRect>
  private let dismissAction: () -> Void

  @Environment(\.colorScheme) private var colorScheme

  private var containerBounds: CGRect { geometryProxy.containerBounds }
  private var spotlightFrame: CGRect { config.frame(id: selected, anchor: anchor, proxy: geometryProxy) }

  var actions: HelpInfoSpotlightOverlayActions {
    .init(
      dismiss: self.dismissAction,
      previous: { self.previousAction(selected: selected, anchors: anchors, scrollViewProxy: scrollViewProxy) },
      next: { self.nextAction(selected: selected, anchors: anchors, scrollViewProxy: scrollViewProxy) }
    )
  }

  init(
    selection: Binding<ID?>,
    animationNamespace: Namespace.ID,
    config: HelpInfoOverlayConfig<ID, Overlay>,
    anchors: [ID: Anchor<CGRect>],
    geometryProxy: GeometryProxy,
    scrollViewProxy: ScrollViewProxy?,
    selected: ID,
    anchor: Anchor<CGRect>,
    dismissAction: @escaping () -> Void
  ) {
    self._selection = selection
    self.animationNamespace = animationNamespace
    self.config = config
    self.anchors = anchors
    self.geometryProxy = geometryProxy
    self.scrollViewProxy = scrollViewProxy
    self.selected = selected
    self.anchor = anchor
    self.dismissAction = dismissAction
  }

  var body: some View {
    // Only tick every frame while a move between items is in flight.
    TimelineView(.animation(paused: transition == nil)) { context in
      let current = displayed(at: context.date)
      ZStack(alignment: .topLeading) {
        // The mask that dims everything on the screen but the item being focused on.
        spotlightMask(spotlightFrame: current.spotlight)
          .zIndex(1)

        // The information card that shows the help info for the item being focused on.
        config.generator(selected, actions, colorScheme)
          // Generate image from view for proper animation of contents when the view moves and resizes.
          .drawingGroup()
          .onGeometryChange(for: CGSize.self) {
            $0.frame(in: .named(SpotlightCoordinateSpace.name)).size
          } action: { panelSize in
            self.panelSize = panelSize
          }
          .frame(maxWidth: containerBounds.width - config.viewConfig.horizontalPadding * 2)
          .position(current.card)
          .clipped()
          .zIndex(2)
      }
      .frame(width: containerBounds.width, height: containerBounds.height)
      .offset(x: -geometryProxy.safeAreaInsets.leading, y: -geometryProxy.safeAreaInsets.top)
      // Outside of a move, animate card position changes (e.g. due to a change in the card's size). During a move, the
      // timeline drives the card location, so no implicit animation must be applied on top of it.
      .animation(transition == nil ? animation : nil, value: current.card)
    }
  }

  private var animation: Animation { .smooth(duration: config.viewConfig.animationDuration) }

  /**
   Calculate the location of the center of the info card for a given spotlight frame.
   */
  private func cardPosition(for spotlightFrame: CGRect) -> CGPoint {
    if panelSize == .zero {
      return .init(x: containerBounds.midX, y: containerBounds.midY)
    }
    return config.place(panelSize: panelSize, spotlightFrame: spotlightFrame, containerBounds: containerBounds)
  }

  /**
   Obtain the progress of the current move between items at the given time, using the same spring that drives the animated
   `scrollTo` so that the overlay and the scrolled content stay in sync.

   - parameter date: the time to evaluate
   - returns: value from 0 to 1 (springs may overshoot slightly) or nil if there is no move in flight
   */
  private func progress(at date: Date) -> Double? {
    guard let transition else { return nil }
    let spring = Spring.smooth(duration: config.viewConfig.animationDuration)
    let elapsed = date.timeIntervalSince(transition.startTime)
    return elapsed >= spring.settlingDuration ? 1.0 : spring.value(target: 1.0, time: elapsed)
  }

  /**
   Obtain the spotlight frame and info card position to show at the given time.
   */
  private func displayed(at date: Date) -> (spotlight: CGRect, card: CGPoint) {
    let targetSpotlight = spotlightFrame
    let targetCard = cardPosition(for: targetSpotlight)
    guard let transition, let fraction = progress(at: date) else { return (targetSpotlight, targetCard) }
    return (
      transition.fromSpotlight.interpolated(to: targetSpotlight, fraction: fraction),
      transition.fromCard.interpolated(to: targetCard, fraction: fraction)
    )
  }

  /**
   Move the spotlight to a new item, scrolling it into view if possible. The scroll and the overlay move are animated
   together.
   */
  private func move(to value: ID) {
    guard value != selection else { return }
    let duration = config.viewConfig.animationDuration
    guard duration > 0 else {
      scrollViewProxy?.scrollTo(value)
      selection = value
      return
    }

    // Start from wherever the overlay is currently drawn, which may be in the middle of a previous move.
    let now = Date()
    let current = displayed(at: now)
    transition = .init(startTime: now, fromSpotlight: current.spotlight, fromCard: current.card)

    withAnimation(animation, completionCriteria: .removed) {
      scrollViewProxy?.scrollTo(value)
      selection = value
    } completion: {
      // Ignore completions from moves that were superseded by a newer one.
      if transition?.startTime == now {
        transition = nil
      }
    }
  }

  private func previousAction(selected: ID, anchors: AnchorMap, scrollViewProxy: ScrollViewProxy?) {
    if let value = config.previousId(selected: selected, anchors: anchors) {
      move(to: value)
    }
  }

  private func nextAction(selected: ID, anchors: AnchorMap, scrollViewProxy: ScrollViewProxy?) {
    if let value = config.nextId(selected: selected, anchors: anchors) {
      move(to: value)
    }
  }

  /**
   Create the masking layer that dims the main view except for the region under the spotlight.
   */
  private func spotlightMask(spotlightFrame: CGRect) -> some View {
    ZStack {

      // The mask that dims everything on the screen.
      spotlightBackingColor
        .opacity(dimmingOpacity)
        .zIndex(3)

      // The region that shows the item to spotlight.
      RoundedRectangle(cornerRadius: config.viewConfig.cornerRadius)
        .frame(width: spotlightFrame.width, height: spotlightFrame.height)
        .position(x: spotlightFrame.midX, y: spotlightFrame.midY)
        .blur(radius: config.viewConfig.blurRadius)
        .blendMode(.destinationOut)
        .zIndex(4)
    }
    .compositingGroup()
    .contentShape(Rectangle())
    .onTapGesture {
      dismissAction()
    }
  }

  private var dimmingOpacity: CGFloat {
    colorScheme == .light ? config.viewConfig.lightModeDimmingOpacity : config.viewConfig.darkModeDimmingOpacity
  }

  private var spotlightBackingColor: Color {
    colorScheme == .light ? config.viewConfig.lightModeMaskColor : config.viewConfig.darkModeMaskColor
  }
}

private extension CGFloat {
  func interpolated(to other: CGFloat, fraction: Double) -> CGFloat { self + (other - self) * fraction }
}

private extension CGPoint {
  func interpolated(to other: CGPoint, fraction: Double) -> CGPoint {
    .init(
      x: x.interpolated(to: other.x, fraction: fraction),
      y: y.interpolated(to: other.y, fraction: fraction)
    )
  }
}

private extension CGRect {
  func interpolated(to other: CGRect, fraction: Double) -> CGRect {
    .init(
      x: minX.interpolated(to: other.minX, fraction: fraction),
      y: minY.interpolated(to: other.minY, fraction: fraction),
      width: width.interpolated(to: other.width, fraction: fraction),
      height: height.interpolated(to: other.height, fraction: fraction)
    )
  }
}
