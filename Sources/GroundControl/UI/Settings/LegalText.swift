// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (c) 2026 Walter Mak

import Foundation

/// What the app tells you about itself, in Settings.
///
/// Every claim here was checked against the code before it was written, and the
/// wording is deliberately narrower than the marketing version. "Collects no
/// data" would be untrue — the app records a couple of hundred characters of
/// your prompts so a row can say what a session is doing. What is true, and
/// stronger, is that none of it leaves the machine and all of it expires.
///
/// Points rather than paragraphs: each line is one claim, which is how it gets
/// read and how it gets checked. A claim that stops being true can then be
/// struck out on its own instead of unpicked from the middle of a sentence.
///
/// If any of this stops being accurate, this file is wrong and must change with
/// the code. It is the one place in the project where a stale comment is a
/// false statement to a user rather than a note to a developer.
///
/// Three things belong here that are easy to leave out because no line of code
/// says them: the Apple Events permission macOS prompts for, every place the
/// app can open something, and every file it reads that another application
/// owns. The first two were missing from the first draft; the third went
/// missing when `GrokBotWatcher` and `GrokSubagentReader` shipped on by
/// default and this page still described hooks alone. Each time the text was
/// true and still left someone surprised, which for a page whose job is trust
/// is the same as being wrong.
enum LegalText {
    static let privacyTitle = "What this app does, and does not do"

    static let privacy = """
        - **Nothing leaves your Mac.** No network connections of any kind: no \
        account, no telemetry, no crash reporting, no analytics, and no server \
        to send anything to.
        - **It does not watch you.** No keystrokes recorded, no screenshots \
        taken, nothing read from other applications' windows. It requests no \
        accessibility permissions.
        - **It reads what your agent already publishes.** Coding assistants \
        can run a command of your choosing when something happens — a \
        documented feature, configured in their own settings files. Ground \
        Control registers there, with your permission.
        - **Three tools are read from disk as well.** Grok Bot writes its \
        status to a cache file and Grok records its sub-agents in its own \
        session folder, neither of which runs a command on an event. Claude \
        for Desktop does run one, but keeps several conversations in one \
        window, so clicking a row could only raise the app — it also writes a \
        small file naming each conversation, and reading that is what lets a \
        click open the right one. Ground Control opens these files to draw a \
        row or find a window and takes nothing else from them: read-only, \
        never written to, never sent anywhere, and only on a Mac where those \
        tools are installed. The two Grok readers can be switched off in \
        Terminal: defaults write com.spacyapps.groundcontrol showsGrokBot \
        -bool NO, and the same for showsGrokSubagentGrouping.
        - **What gets written.** One line per event: the session's folder and \
        name, its state, which terminal or editor it belongs to, and up to 240 \
        characters of the prompt or question so the row can say what is \
        happening, plus the short description of any shell still running in \
        the background. Enough to draw a row, and no more.
        - **It is deleted after a day.** Session files live in your system's \
        temporary folder and are removed 24 hours after their last activity. \
        Nothing is archived, and there is no history to mine.
        - **Animated themes are unpacked while they run.** A theme with moving \
        artwork has its frames copied into a cache folder in ~/Library/Caches/\
        GroundControl so they can be drawn cheaply. It is only the theme's own \
        pictures, and it is emptied at launch, at quit, and whenever the theme \
        changes.
        - **Two optional readings, only if you ask.** "Hold still" in Settings \
        makes the app glance every couple of seconds at how busy the processors \
        are overall, and at the battery level and Low Power Mode. It looks at \
        no process, file or window, keeps nothing, and sends nothing.
        - **It does not act on your behalf.** It never types into your \
        terminal, never answers a prompt for you, and never runs a command \
        your agent proposed. Clicking a row brings that terminal or editor to \
        the front — that is the whole of it.
        - **macOS will ask once for permission to control your terminal.** \
        That prompt is how a click reaches the right tab: a short script that \
        selects the tab and raises the window. It does those two things and \
        nothing else — it cannot type, and it only ever runs when you click a \
        row. Decline it and clicking still raises the application, just not \
        the exact tab.
        - **The only other things it can open** are your themes folder, a \
        session's folder in Finder when you ask for it, the SpacyApps website, \
        the project's page on GitHub (Check for Updates opens its latest \
        release in your browser; the app itself never checks), a conversation \
        in Claude for Desktop when \
        you click its row, and the hook installer — each only when you choose it.
        - **You can check every line of this.** The app is open source, and \
        the script it installs is a few hundred lines of readable Python at \
        ~/.groundcontrol/bin/cc-notify.
        """

    static let licenceTitle = "Licence"

    static let licence = """
        - Ground Control is free software, licensed under the **GNU Affero \
        General Public License, version 3 or later**.
        - You may use it for anything, study how it works, change it, and \
        share it — including commercially.
        - The condition is reciprocal: if you distribute the app or a modified \
        version, you must pass on the same freedoms and make your source \
        available under the same licence.
        - **Affero adds one thing to that:** if you run a modified version as \
        a network service, the people using it over the network must be \
        offered its source too. Ordinary use of this app on your own Mac is \
        unaffected — it makes no network connections at all.
        - The full text ships inside the app and is also at \
        gnu.org/licenses/agpl-3.0.html.
        - **Themes are not covered by it.** Artwork carries whatever licence \
        its author gives it, which is not necessarily this one — check with \
        whoever made a theme before redistributing it.
        - **The name and the theme artwork are reserved.** "Ground Control", \
        "SpacyApps" and the theme characters are trademarks. The theme images \
        are generated with Grok Imagine, then edited and arranged by hand; \
        SpacyApps claims that work and does not permit redistribution. A fork \
        ships under its own name and its own art — the project's TRADEMARK.md \
        has the detail.
        - Copyright © 2026 Walter Mak (SpacyApps).
        """

    static let disclaimerTitle = "Disclaimer"

    static let disclaimer = """
        - **There is no warranty.** This program is distributed in the hope \
        that it will be useful, but WITHOUT ANY WARRANTY — without even the \
        implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR \
        PURPOSE. See the GNU Affero General Public License for more detail.
        - **It is a monitor, not a safety system.** Ground Control reports \
        what your coding assistant tells it, when it tells it. A row may be \
        wrong, late, or missing.
        - **Some assistants never announce that they are waiting**, so those \
        rows never turn red at all. Do not rely on this to catch anything that \
        matters.
        - **It does not supervise your agent.** It cannot stop a command, undo \
        a change, or judge whether something should have happened. Whatever \
        your assistant does, it does with the permissions you gave it, and the \
        responsibility for that stays with you.
        - **Ground Control is not affiliated** with Anthropic, OpenAI, Cursor, \
        xAI, Google, the opencode project, or any other maker of the tools it \
        observes. Product names belong to their owners and are used only to \
        say what works with what.
        """
}
