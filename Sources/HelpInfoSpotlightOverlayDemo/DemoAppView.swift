// Copyright © 2026 Brad Howes. All rights reserved.

import HelpInfoSpotlightOverlay
import SwiftUI

private enum HelpInfo {
  case login
  case addItem
  case deleteItem
  case changeName
}

extension View {
  fileprivate func helpInfoViewTag(_ id: HelpInfo) -> some View { helpInfoViewTag(id: id) }
}

/**
 Simple demonstration of help info spotlighting using the stock ``helpInfoOverlay`` generator.
 */
public struct DemoAppView: View {
  @State private var selectedHelpInfoItem: HelpInfo?

  public init() {}

  public var body: some View {
    NavigationStack {
      VStack {
        Text("Tap the '?' to begin spotlighting.")
        VStack(spacing: 24) {
          Button("Login") {}
            .helpInfoViewTag(.login)
          Spacer()
          HStack(spacing: 48) {
            Button("Add Item") {}
              .helpInfoViewTag(.addItem)
            Button("Delete Item") {}
              .helpInfoViewTag(.deleteItem)
          }
          Spacer()
          Button("Rename") {}
            .helpInfoViewTag(.changeName)
        }
      }
      .toolbar {
        ToolbarItem(placement: .automatic) {
          Button("?") { selectedHelpInfoItem = .login }
        }
      }
    }
    .helpInfoSpotlightOverlay(
      selection: $selectedHelpInfoItem,
      orderedIDs: HelpInfo.allCases,
      generator: helpInfoOverlay
    )
  }
}

extension HelpInfo: CaseIterable, HelpInfoProvider {
  var title: LocalizedStringKey {
    switch self {
    case .login: return "Login"
    case .addItem: return "Add"
    case .deleteItem: return "Delete"
    case .changeName: return "Rename"
    }
  }
  var text: LocalizedStringKey {
    switch self {
    case .login: return "Touch to log in to the system."
    case .addItem: return "Adds a new item to the collection."
    case .deleteItem: return "Delete the current item from the collection."
    case .changeName: return "Change the name of the current item."
    }
  }
}

#Preview {

#if os(macOS)

  DemoAppView()
    .frame(width: 400, height: 400)

#else

  DemoAppView()

#endif

}
