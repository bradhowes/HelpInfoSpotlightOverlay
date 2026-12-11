// Copyright © 2026 Brad Howes. All rights reserved.

import SwiftUI
import Testing
@testable import HelpInfoSpotlightOverlay

/**
 Exercise the in-hierarchy (non-windowed) spotlight overlay by rendering it offscreen. This is the only mode on macOS, and
 the fallback on iOS when `windowedMode` is `.none`.
 */
@MainActor
@Suite("Spotlight overlay rendering")
struct SpotlightOverlayRenderTests {

  /// Records calls made by the overlay into the configuration closures.
  final class Recorder {
    var framed: [String] = []
    var placed: [CGRect] = []
    var generated: [String] = []
    var actions: HelpInfoSpotlightOverlayActions?
    var selection: String?
  }

  private func render(
    selection: String?,
    recorder: Recorder,
    useFramer: Bool = true,
    duplicateTag: Bool = false
  ) -> CGImage? {
    recorder.selection = selection
    let config = HelpInfoOverlayConfig<String, Text>(
      orderedIDs: ["a", "b"],
      viewConfig: .init(scrollToItem: false, windowedMode: .none),
      generator: { id, actions, _ in
        recorder.generated.append(id)
        recorder.actions = actions
        return Text("Help for \(id)")
      },
      placer: { panelSize, spotlightFrame, containerBounds, config in
        recorder.placed.append(spotlightFrame)
        return config.calculatePanelPosition(
          panelSize: panelSize,
          spotlightFrame: spotlightFrame,
          containerBounds: containerBounds
        )
      },
      framer: useFramer ? { id, anchor, proxy, config in
        recorder.framed.append(id)
        return config.calculateItemFrame(anchor: anchor, proxy: proxy)
      } : nil
    )

    let view = VStack(spacing: 40) {
      Text("Item A").helpInfoViewTag(id: "a")
      Text("Item B").helpInfoViewTag(id: "b")
      if duplicateTag {
        // A second view with the same tag; the last one registered wins.
        Text("Item B again").helpInfoViewTag(id: "b")
      }
    }
    .frame(width: 300, height: 400)
    .helpInfoSpotlightOverlay(
      selection: .init(get: { recorder.selection }, set: { recorder.selection = $0 }),
      config: config
    )

    let renderer = ImageRenderer(content: view)
    renderer.proposedSize = .init(width: 300, height: 400)
    return renderer.cgImage
  }

  @Test func noOverlayWithoutSelection() {
    let recorder = Recorder()
    #expect(render(selection: nil, recorder: recorder) != nil)
    #expect(recorder.generated.isEmpty)
    #expect(recorder.framed.isEmpty)
  }

  @Test func noOverlayForUnknownSelection() {
    let recorder = Recorder()
    #expect(render(selection: "z", recorder: recorder) != nil)
    #expect(recorder.generated.isEmpty)
  }

  @Test func overlayUsesCustomFramerAndPlacer() {
    let recorder = Recorder()
    #expect(render(selection: "b", recorder: recorder) != nil)
    #expect(recorder.generated.contains("b"))
    #expect(recorder.framed.contains("b"))
    #expect(!recorder.framed.contains("a"))
    // The spotlight frame handed to the placer must come from the framed item, and be non-empty.
    #expect(recorder.placed.contains { $0.width > 0 && $0.height > 0 })
  }

  @Test func overlayWorksWithDefaultFramer() {
    let recorder = Recorder()
    #expect(render(selection: "a", recorder: recorder, useFramer: false) != nil)
    #expect(recorder.generated.contains("a"))
    #expect(recorder.framed.isEmpty)
  }

  @Test func dismissActionClearsSelection() throws {
    let recorder = Recorder()
    #expect(render(selection: "a", recorder: recorder) != nil)
    let actions = try #require(recorder.actions)
    actions.dismiss()
    #expect(recorder.selection == nil)
  }

  @Test func duplicateTagsStillProduceOverlay() {
    let recorder = Recorder()
    #expect(render(selection: "b", recorder: recorder, duplicateTag: true) != nil)
    #expect(recorder.framed.contains("b"))
  }
}
