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
    let arguments = ProcessInfo.processInfo.arguments
    // UI tests disable animations for deterministic snapshots, unless "ANIMATIONS" asks to keep them.
    if arguments.contains("UITEST") && !arguments.contains("ANIMATIONS") {
#if canImport(UIKit)
      UIView.setAnimationsEnabled(false)
#endif
      self.enableAnimations = false
    } else {
      self.enableAnimations = true
    }
    self.enableScrollTo = !arguments.contains("NO_SCROLLTO")
  }

  var body: some Scene {
    WindowGroup {
      ContentView(enableAnimations: enableAnimations, enableScrollTo: enableScrollTo)
    }
  }
}
