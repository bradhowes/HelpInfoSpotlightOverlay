// Copyright © 2026 Brad Howes. All rights reserved.
//
// Originally based on code by Artem Mirzabekian -- https://github.com/Livsy90/TutorialSpotlight -- but the architecture and
// feature set is vastly different now.

import SwiftUI

extension View {

  /**
   Install a help info overlay onto the current view hierarchy.

   - parameter selection: a binding to the state variable that controls which item is under the spotlight.
   - parameter config: the complete configuration for the overlay view and operation.
   - returns: the modified view
   */
  public func helpInfoSpotlightOverlay<ID: Hashable, Overlay: View>(
    selection: Binding<ID?>,
    config: HelpInfoOverlayConfig<ID, Overlay>
  ) -> some View {
    modifier(SpotlightOverlayModifier(selection: selection, config: config))
  }

  /**
   Install a help info overlay onto the current view.

   - parameter selection: a binding to the state variable that controls which item is under the spotlight.
   - parameter orderedIDs: the collection of IDs that indicate the views to show help info for.
   - parameter viewConfig: view configuration used when showing the help info.
   - parameter generator: a view generator that shows the help info text and controls to change the view under the spotlight.
   - parameter placer: optional function that determines where to put the help info overlay in relation to the item under the
   spotlight. The default behavior is found in the `Config.place` method.
   - parameter framer: optional function that generates the frame of the item under the spotlight. The default behavior is found
   in the `Config.frame` method.
   - returns: the modified view
   */
  public func helpInfoSpotlightOverlay<ID: Hashable, Overlay: View>(
    selection: Binding<ID?>,
    orderedIDs: [ID] = [],
    viewConfig: HelpInfoSpotlightOverlayViewConfig = .init(),
    generator: @escaping HelpInfoOverlayConfig<ID, Overlay>.Generator,
    placer: HelpInfoOverlayConfig<ID, Overlay>.Placer? = nil,
    framer: HelpInfoOverlayConfig<ID, Overlay>.Framer? = nil
  ) -> some View where ID: HelpInfoProvider {
    helpInfoSpotlightOverlay(
      selection: selection,
      config: .init(
        orderedIDs: orderedIDs,
        viewConfig: viewConfig,
        generator: generator,
        placer: placer,
        framer: framer,
      )
    )
  }

  /**
   Assign an ID value to a view to indicate that it has help information.

   - parameter id: the value to assign
   - returns: modified view
   */
  public func helpInfoViewTag<ID: Hashable>(id: ID) -> some View {
    modifier(ViewTagModifier(id: id))
  }
}
