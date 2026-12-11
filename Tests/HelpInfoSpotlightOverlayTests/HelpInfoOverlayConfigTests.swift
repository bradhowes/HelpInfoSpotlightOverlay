// Copyright © 2026 Brad Howes. All rights reserved.

import SwiftUI
import Testing
@testable import HelpInfoSpotlightOverlay

typealias Config = HelpInfoOverlayConfig<String, EmptyView>

private func makeConfig(
  orderedIDs: [String] = [],
  placer: Config.Placer? = nil
) -> Config {
  .init(orderedIDs: orderedIDs, generator: { _, _, _ in EmptyView() }, placer: placer)
}

@Suite("Corner Cases")
struct ConfigCornerCasesTests {

  @MainActor
  @Test func customViewConfigNoWindowManager() {
    let config: Config = .init(
      orderedIDs: [],
      viewConfig: .init(windowedMode: .none),
      generator: { _, _, _ in EmptyView() }
    )
    #expect(config.windowManager == nil)
  }

  @MainActor
  @Test func customViewConfigWindowManager() {
    let config: Config = .init(
      orderedIDs: [],
      viewConfig: .init(windowedMode: .useCustomWindow),
      generator: { _, _, _ in EmptyView() }
    )
#if os(iOS)
    #expect(config.windowManager != nil)
#endif
#if os(macOS)
    #expect(config.windowManager == nil)
#endif
  }
}

@Suite("Panel placement")
struct PanelPlacementTests {
  // Default view config: horizontalPadding = 16, verticalPadding = 24, verticalSeparation = 24
  let config = makeConfig()
  let container = CGRect(x: 0, y: 0, width: 400, height: 800)
  let panel = CGSize(width: 200, height: 100)

  @Test func placesBelowSpotlightWhenThereIsRoom() {
    let spotlight = CGRect(x: 100, y: 100, width: 100, height: 50)
    let position = config.calculatePanelPosition(panelSize: panel, spotlightFrame: spotlight, containerBounds: container)
    // x: centered on spotlight; y: spotlight.maxY + separation + panel.height / 2
    #expect(position == CGPoint(x: 150, y: 224))
  }

  @Test func placesAboveSpotlightWhenNoRoomBelow() {
    let spotlight = CGRect(x: 100, y: 700, width: 100, height: 50)
    let position = config.calculatePanelPosition(panelSize: panel, spotlightFrame: spotlight, containerBounds: container)
    // y: spotlight.minY - separation - panel.height / 2
    #expect(position == CGPoint(x: 150, y: 626))
  }

  @Test func clampsToTopWhenNoRoomAboveOrBelow() {
    let spotlight = CGRect(x: 100, y: 20, width: 100, height: 760)
    let position = config.calculatePanelPosition(panelSize: panel, spotlightFrame: spotlight, containerBounds: container)
    // y: container.minY + verticalPadding + panel.height / 2
    #expect(position == CGPoint(x: 150, y: 74))
  }

  @Test func clampsToLeadingEdge() {
    let spotlight = CGRect(x: 0, y: 100, width: 40, height: 50)
    let position = config.calculatePanelPosition(panelSize: panel, spotlightFrame: spotlight, containerBounds: container)
    // x: container.minX + horizontalPadding + panel.width / 2
    #expect(position.x == 116)
  }

  @Test func clampsToTrailingEdge() {
    let spotlight = CGRect(x: 360, y: 100, width: 40, height: 50)
    let position = config.calculatePanelPosition(panelSize: panel, spotlightFrame: spotlight, containerBounds: container)
    // x: container.maxX - horizontalPadding - panel.width / 2
    #expect(position.x == 284)
  }

  @Test func placeUsesDefaultAlgorithmWithoutCustomPlacer() {
    let spotlight = CGRect(x: 100, y: 100, width: 100, height: 50)
    #expect(
      config.place(panelSize: panel, spotlightFrame: spotlight, containerBounds: container) ==
      config.calculatePanelPosition(panelSize: panel, spotlightFrame: spotlight, containerBounds: container)
    )
  }

  @Test func placeUsesCustomPlacer() {
    nonisolated(unsafe) var received: (CGSize, CGRect, CGRect)?
    let config = makeConfig { panelSize, spotlightFrame, containerBounds, _ in
      received = (panelSize, spotlightFrame, containerBounds)
      return CGPoint(x: 12, y: 34)
    }
    let spotlight = CGRect(x: 100, y: 100, width: 100, height: 50)
    let position = config.place(panelSize: panel, spotlightFrame: spotlight, containerBounds: container)
    #expect(position == CGPoint(x: 12, y: 34))
    #expect(received?.0 == panel)
    #expect(received?.1 == spotlight)
    #expect(received?.2 == container)
  }
}

@Suite("Item navigation")
struct ItemNavigationTests {
  let config = makeConfig(orderedIDs: ["a", "b", "c", "d"])
  // "c" is not present in the view, so navigation must skip over it.
  let anchors: [String: Int] = ["a": 0, "b": 0, "d": 0]

  @Test func nextMovesForward() {
    #expect(config.nextId(selected: "a", anchors: anchors) == "b")
  }

  @Test func nextSkipsMissingItems() {
    #expect(config.nextId(selected: "b", anchors: anchors) == "d")
  }

  @Test func nextWrapsAround() {
    #expect(config.nextId(selected: "d", anchors: anchors) == "a")
  }

  @Test func previousMovesBackward() {
    #expect(config.previousId(selected: "b", anchors: anchors) == "a")
  }

  @Test func previousSkipsMissingItems() {
    #expect(config.previousId(selected: "d", anchors: anchors) == "b")
  }

  @Test func previousWrapsAround() {
    #expect(config.previousId(selected: "a", anchors: anchors) == "d")
  }

  @Test func unknownSelectionReturnsNil() {
    #expect(config.nextId(selected: "z", anchors: anchors) == nil)
    #expect(config.previousId(selected: "z", anchors: anchors) == nil)
  }

  @Test func noAnchorsReturnsNil() {
    let empty: [String: Int] = [:]
    #expect(config.nextId(selected: "a", anchors: empty) == nil)
    #expect(config.previousId(selected: "a", anchors: empty) == nil)
  }

  @Test func singleVisibleItemReturnsItself() {
    let only: [String: Int] = ["b": 0]
    #expect(config.nextId(selected: "b", anchors: only) == "b")
    #expect(config.previousId(selected: "b", anchors: only) == "b")
  }
}
