// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (c) 2026 Walter Mak

import AppKit

/// Builds the status-item menu.
///
/// Pure construction — every item routes back through a callback so the menu
/// owns no state of its own.
final class StatusMenu: NSObject {
    struct Actions {
        var togglePanel: () -> Void
        var toggleAlwaysOnTop: () -> Void
        var toggleAllSpaces: () -> Void
        var selectTheme: (String?) -> Void
        var openThemesFolder: () -> Void
        var openSettings: () -> Void
        /// Turns one integration on or off. Hooks are plumbing rather than
        /// taste, so they live in the menu beside the other switches rather than
        /// in Settings, which is for how the panel looks.
        var toggleHook: (HookInstaller.Target, Bool) -> Void
        /// What the panel is showing, so each row can say whether anything has
        /// arrived from that agent.
        var currentSessions: () -> [Session]
        var quit: () -> Void
    }

    private let preferences: Preferences
    private let actions: Actions

    init(preferences: Preferences = .shared, actions: Actions) {
        self.preferences = preferences
        self.actions = actions
    }

    func build(panelVisible: Bool, activeTheme: Theme) -> NSMenu {
        let menu = NSMenu()

        menu.addItem(item(
            title: panelVisible ? "Hide Panel" : "Show Panel",
            action: #selector(togglePanel)
        ))
        menu.addItem(.separator())

        menu.addItem(item(
            title: "Always on Top",
            action: #selector(toggleAlwaysOnTop),
            isOn: preferences.alwaysOnTop
        ))
        menu.addItem(item(
            title: "Show on All Spaces",
            action: #selector(toggleAllSpaces),
            isOn: preferences.showOnAllSpaces
        ))
        menu.addItem(.separator())

        menu.addItem(themeMenu(activeTheme: activeTheme))
        menu.addItem(item(title: "Settings…", action: #selector(openSettings), key: ","))
        menu.addItem(checkForUpdates())
        menu.addItem(.separator())

        // The first thing a new user must do is run a script from inside an app
        // bundle in Terminal, which is the least friendly step in the product.
        // Offering it here is an invitation rather than the app installing
        // itself uninvited — the distinction HookUpdater is careful about.
        menu.addItem(hooksMenu())
        menu.addItem(.separator())

        menu.addItem(item(title: "Quit Ground Control", action: #selector(quit), key: "q"))
        return menu
    }

    /// Each integration, whether it is on, and whether anything has ever
    /// arrived from it.
    ///
    /// Real switches rather than ticks: a menu item can carry a view, and a
    /// switch says "this is a thing you can turn off" where a tick only says
    /// "registered". The title spells out what the submenu does, because
    /// "Hooks" alone tells you nothing about whether it is a status display or
    /// a control.
    private func hooksMenu() -> NSMenuItem {
        let parent = NSMenuItem(
            title: "Hooks (install, uninstall, status)",
            action: nil,
            keyEquivalent: ""
        )
        let submenu = NSMenu()
        // A menu disables anything without an action, and an item carrying a
        // view has none — its view is the action.
        submenu.autoenablesItems = false

        let sessions = actions.currentSessions()
        var rows = [SetupStatus.summary(sessions: sessions)]
        // A second switch only when there is a second decision to make.
        if let opencode = SetupStatus.opencode(sessions: sessions) { rows.append(opencode) }
        if let codex = SetupStatus.codex(sessions: sessions) { rows.append(codex) }

        for agent in rows {
            let entry = NSMenuItem()
            entry.view = HookMenuRow(agent: agent, width: 340) { [actions] on in
                actions.toggleHook(agent.target ?? .all, on)
            }
            entry.isEnabled = true
            submenu.addItem(entry)
        }

        submenu.addItem(.separator())
        for line in SetupStatus.facts() { submenu.addItem(note(line)) }

        submenu.addItem(.separator())
        submenu.addItem(contextMeterLink())

        if let trouble = emitterTrouble() {
            submenu.addItem(.separator())
            submenu.addItem(note(trouble))
        }
        parent.submenu = submenu
        return parent
    }

    private func emitterTrouble() -> String? {
        let emitter = SetupStatus.emitter()
        let anyOn = SetupStatus.summary(sessions: []).registered
        if !emitter.installed && anyOn {
            return "An agent is switched on but the reporting script is missing"
        }
        if emitter.current == false {
            return "Reporting script is older than this app — relaunch to update it"
        }
        return nil
    }

    /// Where to learn about the context meter.
    ///
    /// The meter is a Claude Code mod the user loads themselves — the app only
    /// reads what it reports, and installs nothing — so there is no switch to
    /// offer, only somewhere to read how. Without this entry nobody who stops
    /// at "a session appears" would learn the meter exists.
    ///
    /// A heading with the link indented under it, in the same column as the
    /// integrations above, rather than a bare line at the menu's edge. The
    /// trailing ↗ and the tooltip follow Get More Themes: it hands you to a
    /// browser, and the tooltip names where.
    private func contextMeterLink() -> NSMenuItem {
        let entry = NSMenuItem()
        entry.view = MenuLinkRow(
            width: 340,
            heading: "Claude Code",
            // A plugin, which is what the meter is to Claude Code.
            symbol: "puzzlepiece.extension.fill",
            link: "Context meter: how to enable ↗",
            toolTip: Brand.contextMeterGuide?.absoluteString,
            onOpen: { Brand.openContextMeterGuide() }
        )
        entry.isEnabled = true
        return entry
    }

    /// A line that explains rather than does — smaller and grey, so it never
    /// reads as an action that is merely unavailable.
    private func note(_ text: String) -> NSMenuItem {
        let entry = NSMenuItem(title: text, action: nil, keyEquivalent: "")
        entry.isEnabled = false
        entry.attributedTitle = NSAttributedString(string: "    " + text, attributes: [
            .font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize),
            .foregroundColor: NSColor.secondaryLabelColor
        ])
        return entry
    }

    private func themeMenu(activeTheme: Theme) -> NSMenuItem {
        let parent = NSMenuItem(title: "Theme", action: nil, keyEquivalent: "")
        let submenu = NSMenu()

        // Near the top, not at the bottom. Under however many themes are
        // installed — eight on this machine — the one item that leads anywhere
        // new was the easiest in the menu to miss.
        //
        // Grouped with the built-in rather than given a section of its own:
        // above the rule is what you have before you have anything, and where
        // to get more; below it is what you have installed.
        let usingDefault = preferences.themeName == nil
        let builtIn = item(title: "Default (built-in)", action: #selector(selectDefaultTheme), isOn: usingDefault)
        submenu.addItem(builtIn)
        submenu.addItem(getMoreThemes())

        let themes = ThemeLoader.availableThemes()
        if !themes.isEmpty { submenu.addItem(.separator()) }
        for folder in themes {
            let name = folder.lastPathComponent
            let entry = item(
                title: name,
                action: #selector(selectTheme(_:)),
                isOn: preferences.themeName == name
            )
            entry.representedObject = name
            submenu.addItem(entry)
        }

        submenu.addItem(.separator())
        submenu.addItem(item(title: "Open Themes Folder…", action: #selector(openThemesFolder)))

        parent.submenu = submenu
        return parent
    }

    /// The way out to where themes come from.
    ///
    /// A menu cannot hold a bright button, so the weight is carried by a tinted
    /// symbol and a semibold title — enough to read as a different kind of
    /// thing from the eight folder names under it, without shouting in a system
    /// menu that is otherwise plain text.
    ///
    /// `withSymbolConfiguration(paletteColors:)` because a template image
    /// ignores a fill colour and comes out the menu's own grey.
    ///
    /// **No ellipsis.** On macOS "…" promises a dialog that will ask you
    /// something before anything happens, and this asks nothing — it hands you
    /// to a browser. The trailing ↗ is the ordinary mark for leaving the app,
    /// and the tooltip names the destination, so hovering answers "where does
    /// this go" without anyone having to click to find out.
    private func getMoreThemes() -> NSMenuItem {
        let title = "Get More Themes ↗"
        let entry = NSMenuItem(title: title, action: #selector(openThemeStore), keyEquivalent: "")
        entry.target = self
        entry.toolTip = Brand.themeStore?.absoluteString
        entry.attributedTitle = NSAttributedString(
            string: title,
            attributes: [
                // Semibold at the menu's own size — a hard-coded point size
                // would ignore the system's menu-text setting.
                .font: NSFont.systemFont(
                    ofSize: NSFont.menuFont(ofSize: 0).pointSize, weight: .semibold
                ),
                .foregroundColor: Self.storeTint
            ]
        )
        if let symbol = NSImage(systemSymbolName: "paintpalette.fill",
                                accessibilityDescription: "Get more themes") {
            entry.image = symbol.withSymbolConfiguration(
                NSImage.SymbolConfiguration(paletteColors: [Self.storeTint])
            )
        }
        return entry
    }

    /// Opens the latest release in the browser; the app itself never checks.
    ///
    /// Plain, unlike Get More Themes: this is housekeeping, not something to
    /// draw the eye to. It ends in ↗ rather than "…" for the same reason that
    /// item does: it asks nothing and hands you to a browser. The tooltip says
    /// where it goes.
    private func checkForUpdates() -> NSMenuItem {
        let entry = item(title: "Check for Updates ↗", action: #selector(openLatestRelease))
        entry.toolTip = Brand.latestRelease?.absoluteString
        return entry
    }

    /// The same violet Settings uses for its headings and its own Get More
    /// Themes button, so the two entry points read as one thing.
    private static let storeTint = NSColor(srgbRed: 0.725, green: 0.640, blue: 0.890, alpha: 1)

    private func item(title: String,
                      action: Selector,
                      isOn: Bool = false,
                      key: String = "") -> NSMenuItem {
        let entry = NSMenuItem(title: title, action: action, keyEquivalent: key)
        entry.target = self
        entry.state = isOn ? .on : .off
        return entry
    }

    @objc private func togglePanel() { actions.togglePanel() }
    @objc private func toggleAlwaysOnTop() { actions.toggleAlwaysOnTop() }
    @objc private func toggleAllSpaces() { actions.toggleAllSpaces() }
    @objc private func openThemesFolder() { actions.openThemesFolder() }
    @objc private func openThemeStore() { Brand.openThemeStore() }
    @objc private func openLatestRelease() { Brand.openLatestRelease() }
    @objc private func openSettings() { actions.openSettings() }
    @objc private func quit() { actions.quit() }
    @objc private func selectDefaultTheme() { actions.selectTheme(nil) }

    @objc private func selectTheme(_ sender: NSMenuItem) {
        actions.selectTheme(sender.representedObject as? String)
    }
}
