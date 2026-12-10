import Foundation

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

guard CommandLine.arguments.count == 3,
      let day = Int(CommandLine.arguments[1]), (1...12).contains(day) else {
    fail("Usage: swift aoc.swift <day 1-12> <input-file>")
}

let script = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .appendingPathComponent("src")
    .appendingPathComponent(String(format: "day%02d.swift", day))
let process = Process()
process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
process.arguments = ["swift", script.path, CommandLine.arguments[2]]
do {
    try process.run()
    process.waitUntilExit()
    exit(process.terminationStatus)
} catch {
    fail("Could not run day \(day): \(error.localizedDescription)")
}
