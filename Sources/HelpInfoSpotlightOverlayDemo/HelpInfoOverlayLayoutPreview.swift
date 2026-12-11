// Copyright © 2026 Brad Howes. All rights reserved.

import HelpInfoSpotlightOverlay
import SwiftUI

#Preview {
  VStack(spacing: 32) {
    HelpInfoOverlayLayout {
      Text("Title Width")
        .font(.title3.weight(.bold))
      Text(
"""
The quick fox.
The quick fox.
"""
      )
        .font(.footnote)
    }
    .border(.black, width: 1)
    .background(.yellow)

    HelpInfoOverlayLayout {
      Text("Body Width")
        .font(.title3.weight(.bold))
      Text(
"""
The quick brown fox jumped.
The quick brown fox sat.
"""
      )
        .font(.footnote)
    }
    .border(.black, width: 1)
    .background(.yellow)

    HelpInfoOverlayLayout {
      Text("Wrapped by Parent Width")
        .font(.title3.weight(.bold))
      Text(
"""
The quick brown fox jumped over the lazy fox. \
The quick brown fox jumped over the lazy fox. \
The quick brown fox jumped over the lazy fox.
"""
      )
      .font(.footnote)
    }
    .border(.black, width: 1)
    .background(.yellow)

    HelpInfoOverlayLayout {
      Text("Wrapped by maxWidth")
        .font(.title3.weight(.bold))
      Text(
"""
The quick brown fox jumped over the lazy fox. \
The quick brown fox jumped over the lazy fox. \
The quick brown fox jumped over the lazy fox.
"""
      )
      .font(.footnote)
    }
    .frame(maxWidth: 260)
    .border(.black, width: 1)
    .background(.yellow)
  }
}
