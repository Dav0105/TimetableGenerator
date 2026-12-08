// The Swift Programming Language
// https://docs.swift.org/swift-book
import DDKit
import ArgumentParser

@main
struct TimetableGeneratorCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "timetable-generator",
        abstract: "A Swift command-line tool for generating timetables.",
        version: "1.0.0",
        subcommands: [HelloWorld.self, Generate.self],
        defaultSubcommand: HelloWorld.self
    )

    struct HelloWorld: ParsableCommand {
        func run() throws {
            print("Hello, world!")
        }
    }

    struct Generate: ParsableCommand {
        func run() throws {
            // Implement the logic for generating timetables here
            print("Generating timetable...")

            Scheduler.getTimetables()
        }
    }
}

