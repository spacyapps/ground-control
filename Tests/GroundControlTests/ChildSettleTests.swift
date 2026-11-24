// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (c) 2026 Walter Mak

import XCTest
@testable import GroundControl

/// A parent's `Stop` closes children that never said they finished.
///
/// The built-in `web-fetch` subagent fires neither `SubagentStart` nor
/// `SubagentStop` (measured 2026-11-24 on Claude Code 2.1.331, foreground and
/// background; docs/HOOK-PAYLOADS.md). Its tool calls carry its `agent_id`, so
/// a child row appears and, before this, read "working" forever.
///
/// Runs the real script, for the reason `EmitterDialectTests` does.
final class ChildSettleTests: XCTestCase {
    private var home = URL(fileURLWithPath: NSTemporaryDirectory())

    override func setUpWithError() throws {
        home = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("child-settle-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: home)
    }

    private var emitter: String {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Scripts/cc-notify").path
    }

    private func emit(_ payload: String) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
        process.arguments = [emitter]
        process.environment = ["TMPDIR": home.path + "/"]
        let input = Pipe()
        process.standardInput = input
        process.standardOutput = Pipe()
        process.standardError = Pipe()
        try process.run()
        input.fileHandleForWriting.write(Data(payload.utf8))
        try input.fileHandleForWriting.close()
        process.waitUntilExit()
    }

    private func child(_ agentID: String) throws -> [String: Any] {
        let file = home.appendingPathComponent("groundcontrol/agents/s1__\(agentID).jsonl")
        let text = try String(contentsOf: file, encoding: .utf8)
        let last = try XCTUnwrap(text.split(separator: "\n").last)
        return try XCTUnwrap(JSONSerialization.jsonObject(with: Data(last.utf8)) as? [String: Any])
    }

    /// A web-fetch child's tool call, as the probe captured it (ids shortened).
    private func fetch(_ agentID: String) -> String {
        #"{"session_id":"s1","agent_id":"\#(agentID)","agent_type":"web-fetch","#
            + #""hook_event_name":"PreToolUse","tool_name":"WebFetch","#
            + #""tool_input":{"url":"https://example.com","prompt":"title"},"cwd":"/tmp/demo"}"#
    }

    private func stop(running: [String]?) -> String {
        let tasks = running.map { ids in
            ",\"background_tasks\":[" + ids.map {
                #"{"id":"\#($0)","type":"subagent","status":"running","agent_type":"web-fetch"}"#
            }.joined(separator: ",") + "]"
        } ?? ""
        return #"{"session_id":"s1","hook_event_name":"Stop","cwd":"/tmp/demo","#
            + #""last_assistant_message":"done""# + tasks + "}"
    }

    /// Foreground: the child blocks the parent, so the parent's Stop means it ended.
    func testForegroundChildIsDoneWhenTheParentStops() throws {
        try emit(fetch("a67d"))
        XCTAssertEqual(try child("a67d")["state"] as? String, "working")

        try emit(stop(running: []))
        XCTAssertEqual(try child("a67d")["state"] as? String, "done")
    }

    /// Background: the parent stops while waiting. The list names the child,
    /// so it stays working; the next Stop, with the child gone, closes it.
    func testBackgroundChildWaitsUntilItLeavesTheList() throws {
        try emit(fetch("a67d"))
        try emit(stop(running: ["a67d"]))
        // The parent is waiting on it; it is not finished.
        XCTAssertEqual(try child("a67d")["state"] as? String, "working")

        try emit(stop(running: []))
        XCTAssertEqual(try child("a67d")["state"] as? String, "done")
    }

    /// A Stop with no list says nothing about children, so nothing moves.
    func testStopWithoutAListLeavesChildrenAlone() throws {
        try emit(fetch("a67d"))
        try emit(stop(running: nil))
        XCTAssertEqual(try child("a67d")["state"] as? String, "working")
    }

    /// The display trims the list to eight; the check must not. A ninth
    /// running child trimmed away would read as finished.
    func testEveryListedChildIsKeptNotJustTheOnesShown() throws {
        let ids = (1...10).map { "a\($0)" }
        for id in ids { try emit(fetch(id)) }
        try emit(stop(running: ids))
        for id in ids {
            XCTAssertEqual(try child(id)["state"] as? String, "working", id)
        }
    }

    /// A teammate outlives the lead's turn. Once it has been idle, it is on a
    /// team, and the lead's Stop is not its business.
    func testTeammateIsLeftAlone() throws {
        let idle = #"{"session_id":"s1","agent_id":"abeta","agent_type":"beta","#
            + #""hook_event_name":"TeammateIdle","teammate_name":"beta","team_name":"t"}"#
        try emit(idle)
        try emit(fetch("abeta"))
        try emit(stop(running: []))
        XCTAssertEqual(try child("abeta")["state"] as? String, "working")
    }

    /// The parent's own row is written as it always was.
    func testTheParentRowStillReadsDone() throws {
        try emit(fetch("a67d"))
        try emit(stop(running: []))
        let file = home.appendingPathComponent("groundcontrol/s1.jsonl")
        let last = try XCTUnwrap(try String(contentsOf: file, encoding: .utf8).split(separator: "\n").last)
        let row = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(last.utf8)) as? [String: Any])
        XCTAssertEqual(row["state"] as? String, "done")
    }
}
