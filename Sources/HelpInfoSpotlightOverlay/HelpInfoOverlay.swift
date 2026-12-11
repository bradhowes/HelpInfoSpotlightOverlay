// Copyright © 2026 Brad Howes. All rights reserved.

import SwiftUI

/**
 Example definition of an overlay that presents the help information for a view tagged by ``helpInfoViewTag``.

 This can be used as-is if the `ID` generic implements ``HelpInfoProvider``. The overlay contains three buttons that correspond to
 the actions found in  ``HelpInfoSpotlightOverlayActions``:

 * `cancel` -- dismiss the spotlight overlay
 * `previous` -- show the previous item in the collection of IDs
 * `next` -- show the next item in the collection of IDs

 The collection of IDs is not found here but is captured in the action closures that is handed to this function. There is no
 business logic here, just presentation.

 - parameter item: the ID of the view being spotlit.
 - parameter actions: the collection of actions for buttons in the overlay view
 - returns: overlay view
 */
public func helpInfoOverlay<ID: Hashable & HelpInfoProvider>(
  for item: ID,
  actions: HelpInfoSpotlightOverlayActions,
  colorScheme: ColorScheme
) -> some View {
  VStack(spacing: 16) {
    HelpInfoOverlayLayout {
      Text(item.title)
        .font(.title3.weight(.bold))
        .contentTransition(.opacity)
      Text(item.text)
        .foregroundStyle(.primary)
        .contentTransition(.opacity)
    }
    .overlay(alignment: .topTrailing) {
      Button {
        actions.dismiss()
      } label: {
        Image(systemName: "xmark")
      }
      .accessibilityLabel("exit")
      .accessibilityHint("Double tap to quit help spotlight")
    }
    HStack(spacing: 24) {
      Button {
        actions.previous()
      } label: {
        Image(systemName: "arrowshape.left.fill")
      }
      .accessibilityLabel("previous")
      .accessibilityHint("Double tap to go to previous help item")
      Button {
        actions.next()
      } label: {
        Image(systemName: "arrowshape.right.fill")
      }
      .accessibilityLabel("next")
      .accessibilityHint("Double tap to go to next help item")
    }
    .fontWeight(.semibold)
  }
  .padding(20)
  .background {
    RoundedRectangle(cornerRadius: 28)
      .fill(colorScheme == .light ? .white.mix(with: .black, by: 0.2) : .black.mix(with: .white, by: 0.2))
  }
  .overlay(
    RoundedRectangle(cornerRadius: 28)
      .strokeBorder(.quinary, lineWidth: 2)
  )
}
