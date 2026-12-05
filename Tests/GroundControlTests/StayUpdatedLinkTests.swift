// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (c) 2026 Walter Mak

import AppKit
import XCTest
@testable import GroundControl

/// "Check for Updates" and "Stay Updated". The app never checks for a new
/// version itself, so both are links that open in the browser. A link can rot
/// in three ways: the README heading gets renamed, the menu item goes missing,
/// or the privacy page stops saying how updates work.
final class StayUpdatedLinkTests: XCTestCase {
    private var repoRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    }

    /// GitHub's anchor for a heading: lowercased, punctuation dropped, spaces to hyphens.
    private func anchor(_ heading: String) -> String {
        let kept = heading.lowercased().filter { $0.isLetter || $0.isNumber || $0 == " " || $0 == "-" }
        return kept.replacingOccurrences(of: " ", with: "-")
    }

    func testStayUpdatedPointsAtARealREADMEHeading() throws {
        let url = try XCTUnwrap(Brand.stayUpdatedGuide)
        XCTAssertEqual(url.host, "github.com")
        let fragment = try XCTUnwrap(url.fragment)
        let readme = try String(contentsOf: repoRoot.appendingPathComponent("README.md"), encoding: .utf8)
        let anchors = readme.split(separator: "\n")
            .filter { $0.hasPrefix("#") }
            .map { anchor($0.drop(while: { $0 == "#" || $0 == " " }).description) }
        XCTAssertTrue(anchors.contains(fragment), "no README heading has the anchor #\(fragment)")
    }

    /// The README's own download link uses the same page, so the two can't
    /// drift apart without this failing.
    func testCheckForUpdatesIsTheREADMEDownloadPage() throws {
        let url = try XCTUnwrap(Brand.latestRelease).absoluteString
        let readme = try String(contentsOf: repoRoot.appendingPathComponent("README.md"), encoding: .utf8)
        XCTAssertTrue(readme.contains("(\(url))"), "README's download link no longer points at \(url)")
    }

    func testTheMenuOffersCheckForUpdatesWithItsDestinationInTheTooltip() throws {
        let actions = StatusMenu.Actions(
            togglePanel: {},
            toggleAlwaysOnTop: {},
            toggleAllSpaces: {},
            selectTheme: { _ in },
            openThemesFolder: {},
            openSettings: {},
            toggleHook: { _, _ in },
            currentSessions: { [] },
            quit: {}
        )
        let menu = StatusMenu(actions: actions).build(panelVisible: true, activeTheme: DefaultTheme.theme)
        let entry = try XCTUnwrap(menu.items.first { $0.title.hasPrefix("Check for Updates") })
        XCTAssertTrue(entry.title.hasSuffix("↗"), "leaving the app is marked like Get More Themes")
        XCTAssertEqual(entry.toolTip, Brand.latestRelease?.absoluteString)
        XCTAssertNotNil(entry.action)
    }

    /// A user who sees "Check for Updates" could reasonably assume the app
    /// phones home. The privacy page has to say it doesn't.
    func testThePrivacyPageSaysTheAppNeverChecks() {
        XCTAssertTrue(LegalText.privacy.contains("Check for Updates"))
        XCTAssertTrue(LegalText.privacy.contains("never checks"))
    }
}
