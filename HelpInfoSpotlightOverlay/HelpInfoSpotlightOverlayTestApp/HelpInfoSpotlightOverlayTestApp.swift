// Copyright © 2026 Brad Howes. All rights reserved.

#if canImport(UIKit)
import UIKit
#endif

#if canImport(AppKit)
import AppKit
#endif

import SwiftUI

@main
struct HelpInfoSpotlightOverlayTestApp: App {

  let enableAnimations: Bool
  let enableScrollTo: Bool

  init() {
    if ProcessInfo.processInfo.arguments.contains("UITEST") {
#if canImport(UIKit)
      UIView.setAnimationsEnabled(false)
#endif
      self.enableAnimations = false
    } else {
      self.enableAnimations = true
    }
    self.enableScrollTo = !ProcessInfo.processInfo.arguments.contains("NO_SCROLLTO")
  }

  var body: some Scene {
    WindowGroup {
      ContentView(enableAnimations: enableAnimations, enableScrollTo: enableScrollTo)
    }
  }
}
