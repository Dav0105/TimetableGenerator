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
            print("Generating timetables...")
            let courses: [Course] = [
                Course(id: 0, name: "202.1"),
                Course(id: 1, name: "202.2"),
                Course(id: 2, name: "301.1"),
                Course(id: 3, name: "301.2"),
                Course(id: 4, name: "302.1"),
                Course(id: 5, name: "303.1"),
                Course(id: 6, name: "303.1"),
                Course(id: 7, name: "303.1"),
            ]
            let elapsed = measure {
                Scheduler.getTimetables(
                    courses: courses, 
                    numRooms: 3, 
                    numSlots: 4
                )
            }

            print("Time to generate: \(elapsed.humanFormat)")
        }
    }
}

