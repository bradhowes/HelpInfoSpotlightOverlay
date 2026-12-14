// Copyright © 2026 Brad Howes. All rights reserved.

import Foundation
import SnapshotTesting
import SwiftUI
import XCTest

extension XCTestCase {
  var waitforExistenceTimeout: Double { 10.0 }
  var imagePrecision: Float { 0.9 }
  var perceptualPrecision: Float { 0.9 }

  func app(_ launchArguments: [String] = ["UITEST", "NO_SCROLLTO"], launchHelp: Bool = true) -> XCUIApplication {
    let app = XCUIApplication()
    app.launchArguments = launchArguments
    app.launch()
    app.activate()
    if launchHelp {
      XCTAssertTrue(app/*@START_MENU_TOKEN@*/.buttons["questionmark.circle"]/*[[".otherElements[\"questionmark.circle\"].buttons",".otherElements.buttons[\"questionmark.circle\"]",".buttons[\"questionmark.circle\"]"],[[[-1,2],[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.firstMatch.waitForExistence(timeout: waitforExistenceTimeout))
      app/*@START_MENU_TOKEN@*/.buttons["questionmark.circle"]/*[[".otherElements[\"questionmark.circle\"].buttons",".otherElements.buttons[\"questionmark.circle\"]",".buttons[\"questionmark.circle\"]"],[[[-1,2],[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.firstMatch.tap()
      // Make sure that the view is up and available
      XCTAssertTrue(app.buttons["xmark"].firstMatch.waitForExistence(timeout: waitforExistenceTimeout))
      XCTAssertTrue(app.buttons["xmark"].isHittable)
    }
    return app
  }

  func delay(for timeInterval: TimeInterval) {
    let delayExpectation = XCTestExpectation()
    delayExpectation.isInverted = true
    wait(for: [delayExpectation], timeout: timeInterval)
  }

  var snapshot: Snapshotting<UIImage, UIImage> { .image(precision: imagePrecision, perceptualPrecision: perceptualPrecision) }
  var isOnGithub: Bool { !(ProcessInfo.processInfo.environment["SNAPSHOT_ARTIFACTS"]?.isEmpty ?? true) }
}

extension TimeInterval {
  static var animation: Self { 1.0 }
}

final class HelpInfoSpotlightOverlayTestAppUITests_Dark: XCTestCase {

  override func setUp() {
    continueAfterFailure = false
    XCUIDevice.shared.appearance = .dark
    XCUIDevice.shared.orientation = .portrait
  }

  @MainActor
  func testShowHelpInfo() throws {
    let image = app().windows.firstMatch.screenshot().image
    delay(for: .animation)
    withSnapshotTesting(record: .failed) {
      if !isOnGithub {
        assertSnapshot(of: image.sansStatusBar, as: snapshot, named: "dark")
      }
    }
  }

  @MainActor
  func testCloseHelpInfo() throws {
    let app = app()
    app.buttons["xmark"].firstMatch.tap()
    XCTAssertTrue(app.buttons["xmark"].firstMatch.waitForNonExistence(timeout: waitforExistenceTimeout))
    delay(for: .animation)
    let image = app.windows.firstMatch.screenshot().image
    withSnapshotTesting(record: .failed) {
      if !isOnGithub {
        assertSnapshot(of: image.sansStatusBar, as: snapshot, named: "dark")
      }
    }
  }

  @MainActor
  func testTapClosesHelpInfo() throws {
    let app = app()
    app.windows.firstMatch.tap(withNumberOfTaps: 1, numberOfTouches: 1)
    XCTAssertTrue(app.buttons["xmark"].firstMatch.waitForNonExistence(timeout: waitforExistenceTimeout))
    delay(for: .animation)
    let image = app.windows.firstMatch.screenshot().image
    withSnapshotTesting(record: .failed) {
      if !isOnGithub {
        assertSnapshot(of: image.sansStatusBar, as: snapshot, named: "dark")
      }
    }
  }

  @MainActor
  func testGotoNextHelpInfo() throws {
    let app = app()
    app/*@START_MENU_TOKEN@*/.buttons["arrowshape.right.fill"]/*[[".otherElements",".buttons[\"next\"]",".buttons[\"arrowshape.right.fill\"]"],[[[-1,2],[-1,1],[-1,0,1]],[[-1,2],[-1,1]]],[0]]@END_MENU_TOKEN@*/.firstMatch.tap()
    delay(for: .animation)
    let image = app.windows.firstMatch.screenshot().image
    withSnapshotTesting(record: .failed) {
      if !isOnGithub {
        assertSnapshot(of: image.sansStatusBar, as: snapshot, named: "dark")
      }
    }
  }

  @MainActor
  func testGotoPreviousHelpInfo() throws {
    let app = app()
    app.buttons["arrowshape.left.fill"].firstMatch.tap()
    delay(for: .animation)
    let image = app.windows.firstMatch.screenshot().image
    withSnapshotTesting(record: .failed) {
      if !isOnGithub {
        assertSnapshot(of: image.sansStatusBar, as: snapshot, named: "dark")
      }
    }
  }

  /**
   Walk through help items with animations and `scrollTo` enabled, including items that must be scrolled into view and a
   move that interrupts one still in flight. No snapshots here since the end state of an animation is timing-sensitive; the
   checks are on which help card is showing.
   */
  @MainActor
  func testAnimatedNavigationWithScrollTo() throws {
    let app = app(["UITEST", "ANIMATIONS"], launchHelp: false)

    // Titles such as "Budget" also appear in the app content, so identify the help card by its (unique) body text.
    func expectCard(_ fragment: String, file: StaticString = #filePath, line: UInt = #line) {
      let text = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", fragment)).firstMatch
      XCTAssertTrue(
        text.waitForExistence(timeout: waitforExistenceTimeout),
        "expected help card containing '\(fragment)'",
        file: file,
        line: line
      )
    }

    app.buttons["questionmark.circle"].firstMatch.tap()
    expectCard("profile and account settings")

    let next = app.buttons["arrowshape.right.fill"].firstMatch
    let previous = app.buttons["arrowshape.left.fill"].firstMatch

    // Walk down to "Past Trips", which must be scrolled into view.
    for fragment in [
      "This is a test.", "This block manages filters.", "'Budget' smart filter", "'Family' smart filter",
      "'Food' smart filter", "Show the plan summary.", "List of previous trips"
    ] {
      next.tap()
      expectCard(fragment)
    }

    // Walk back up, which requires scrolling in the other direction.
    for fragment in [
      "Show the plan summary.", "'Food' smart filter", "'Family' smart filter", "'Budget' smart filter",
      "This block manages filters.", "This is a test."
    ] {
      previous.tap()
      expectCard(fragment)
    }

    // Start a move, and then start another before the first finishes.
    next.tap()
    next.tap()
    expectCard("'Budget' smart filter")

    app.buttons["xmark"].firstMatch.tap()
    XCTAssertTrue(app.buttons["xmark"].waitForNonExistence(timeout: waitforExistenceTimeout))
  }
}

final class HelpInfoSpotlightOverlayTestAppUITests_Light: XCTestCase {

  override func setUp() {
    continueAfterFailure = false
    XCUIDevice.shared.orientation = .portrait
    XCUIDevice.shared.appearance = .light
  }

  @MainActor
  func testShowHelpInfo() throws {
    let image = app().windows.firstMatch.screenshot().image
    delay(for: .animation)
    withSnapshotTesting(record: .failed) {
      if !isOnGithub {
        assertSnapshot(of: image.sansStatusBar, as: snapshot, named: "light")
      }
    }
  }

  @MainActor
  func testCloseHelpInfo() throws {
    let app = app()
    app.buttons["xmark"].firstMatch.tap()
    XCTAssertTrue(app.buttons["xmark"].firstMatch.waitForNonExistence(timeout: waitforExistenceTimeout))
    delay(for: .animation)
    let image = app.windows.firstMatch.screenshot().image
    withSnapshotTesting(record: .failed) {
      if !isOnGithub {
        assertSnapshot(of: image.sansStatusBar, as: snapshot, named: "light")
      }
    }
  }

  @MainActor
  func testTapClosesHelpInfo() throws {
    let app = app()
    app.windows.firstMatch.tap(withNumberOfTaps: 1, numberOfTouches: 1)
    XCTAssertTrue(app.buttons["xmark"].firstMatch.waitForNonExistence(timeout: waitforExistenceTimeout))
    delay(for: .animation)
    let image = app.windows.firstMatch.screenshot().image
    withSnapshotTesting(record: .failed) {
      if !isOnGithub {
        assertSnapshot(of: image.sansStatusBar, as: snapshot, named: "light")
      }
    }
  }

  @MainActor
  func testGotoNextHelpInfo() throws {
    let app = app()
    app/*@START_MENU_TOKEN@*/.buttons["arrowshape.right.fill"]/*[[".otherElements",".buttons[\"next\"]",".buttons[\"arrowshape.right.fill\"]"],[[[-1,2],[-1,1],[-1,0,1]],[[-1,2],[-1,1]]],[0]]@END_MENU_TOKEN@*/.firstMatch.tap()
    delay(for: .animation)
    let image = app.windows.firstMatch.screenshot().image
    withSnapshotTesting(record: .failed) {
      if !isOnGithub {
        assertSnapshot(of: image.sansStatusBar, as: snapshot, named: "light")
      }
    }
  }

  @MainActor
  func testGotoPreviousHelpInfo() throws {
    let app = app()
    app.buttons["arrowshape.left.fill"].firstMatch.tap()
    delay(for: .animation)
    let image = app.windows.firstMatch.screenshot().image
    withSnapshotTesting(record: .failed) {
      if !isOnGithub {
        assertSnapshot(of: image.sansStatusBar, as: snapshot, named: "light")
      }
    }
  }

  /**
   Walk through help items with animations and `scrollTo` enabled, including items that must be scrolled into view and a
   move that interrupts one still in flight. No snapshots here since the end state of an animation is timing-sensitive; the
   checks are on which help card is showing.
   */
  @MainActor
  func testAnimatedNavigationWithScrollTo() throws {
    let app = app(["UITEST", "ANIMATIONS"], launchHelp: false)

    // Titles such as "Budget" also appear in the app content, so identify the help card by its (unique) body text.
    func expectCard(_ fragment: String, file: StaticString = #filePath, line: UInt = #line) {
      let text = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", fragment)).firstMatch
      XCTAssertTrue(
        text.waitForExistence(
          timeout: waitforExistenceTimeout
        ),
        "expected help card containing '\(fragment)'",
        file: file,
        line: line
      )
    }

    app.buttons["questionmark.circle"].firstMatch.tap()
    expectCard("profile and account settings")

    let next = app.buttons["arrowshape.right.fill"].firstMatch
    let previous = app.buttons["arrowshape.left.fill"].firstMatch

    // Walk down to "Past Trips", which must be scrolled into view.
    for fragment in [
      "This is a test.", "This block manages filters.", "'Budget' smart filter", "'Family' smart filter",
      "'Food' smart filter", "Show the plan summary.", "List of previous trips"
    ] {
      next.tap()
      expectCard(fragment)
    }

    // Walk back up, which requires scrolling in the other direction.
    for fragment in [
      "Show the plan summary.", "'Food' smart filter", "'Family' smart filter", "'Budget' smart filter",
      "This block manages filters.", "This is a test."
    ] {
      previous.tap()
      expectCard(fragment)
    }

    // Start a move, and then start another before the first finishes.
    next.tap()
    next.tap()
    expectCard("'Budget' smart filter")

    app.buttons["xmark"].firstMatch.tap()
    XCTAssertTrue(app.buttons["xmark"].waitForNonExistence(timeout: 5))
  }

  @MainActor
  func testAnimatedNavigationForMovie() throws {
    let app = app(["UITEST", "ANIMATIONS"], launchHelp: false)

    // Titles such as "Budget" also appear in the app content, so identify the help card by its (unique) body text.
    func expectCard(_ fragment: String, file: StaticString = #filePath, line: UInt = #line) {
      let text = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", fragment)).firstMatch
      XCTAssertTrue(
        text.waitForExistence(
          timeout: waitforExistenceTimeout
        ),
        "expected help card containing '\(fragment)'",
        file: file,
        line: line
      )
      Thread.sleep(forTimeInterval: .animation)
    }

    app.buttons["questionmark.circle"].firstMatch.tap()
    expectCard("profile and account settings")

    let next = app.buttons["arrowshape.right.fill"].firstMatch
    let previous = app.buttons["arrowshape.left.fill"].firstMatch

    // Walk down to "Past Trips", which must be scrolled into view.
    for fragment in [
      "This is a test.", "This block manages filters.", "'Budget' smart filter", "'Family' smart filter",
      "'Food' smart filter", "Show the plan summary.", "List of previous trips"
    ] {
      next.tap()
      expectCard(fragment)
    }

    // Walk back up, which requires scrolling in the other direction.
    for fragment in [
      "Show the plan summary.", "'Food' smart filter", "'Family' smart filter", "'Budget' smart filter",
      "This block manages filters.", "This is a test."
    ] {
      previous.tap()
      expectCard(fragment)
    }

    // Start a move, and then start another before the first finishes.
    next.tap()
    next.tap()
    expectCard("'Budget' smart filter")

    app.buttons["xmark"].firstMatch.tap()
    XCTAssertTrue(app.buttons["xmark"].waitForNonExistence(timeout: waitforExistenceTimeout))
  }
}

// Source - https://stackoverflow.com/a/48110726
// Posted by Mark Leonard, modified by community. See post 'Timeline' for change history
// Retrieved 2026-06-02, License - CC BY-SA 4.0

public extension UIImage {
  func croppedImage(inRect rect: CGRect) -> UIImage {
    let rad: (Double) -> CGFloat = { deg in
      return CGFloat(deg / 180.0 * .pi)
    }
    var rectTransform: CGAffineTransform
    switch imageOrientation {
    case .left:
      let rotation = CGAffineTransform(rotationAngle: rad(90))
      rectTransform = rotation.translatedBy(x: 0, y: -size.height)
    case .right:
      let rotation = CGAffineTransform(rotationAngle: rad(-90))
      rectTransform = rotation.translatedBy(x: -size.width, y: 0)
    case .down:
      let rotation = CGAffineTransform(rotationAngle: rad(-180))
      rectTransform = rotation.translatedBy(x: -size.width, y: -size.height)
    default:
      rectTransform = .identity
    }
    rectTransform = rectTransform.scaledBy(x: scale, y: scale)
    let transformedRect = rect.applying(rectTransform)
    let imageRef = cgImage!.cropping(to: transformedRect)!
    let result = UIImage(cgImage: imageRef, scale: scale, orientation: imageOrientation)
    return result
  }

  var sansStatusBar: UIImage {
    let height: CGFloat = 32.0
    return croppedImage(inRect: .init(x: 0, y: height, width: self.size.width, height: self.size.height - height))
  }
}
