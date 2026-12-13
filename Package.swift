// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "HelpInfoSpotlightOverlay",
  platforms: [
    .iOS(.v18), .macOS(.v15)
  ],
  products: [
    .library(
      name: "HelpInfoSpotlightOverlay",
      targets: ["HelpInfoSpotlightOverlay"]
    ),
    // Demonstration views and SwiftUI previews. Kept out of the main library so they do not ship with it (nor count
    // against its test coverage).
    .library(
      name: "HelpInfoSpotlightOverlayDemo",
      targets: ["HelpInfoSpotlightOverlayDemo"]
    )
  ],
  dependencies: [
    .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.2")
  ],
  targets: [
    .target(
      name: "HelpInfoSpotlightOverlay"
    ),
    .target(
      name: "HelpInfoSpotlightOverlayDemo",
      dependencies: ["HelpInfoSpotlightOverlay"]
    ),
    .testTarget(
      name: "HelpInfoSpotlightOverlayTests",
      dependencies: [
        "HelpInfoSpotlightOverlay"
      ]
    )
  ]
)
