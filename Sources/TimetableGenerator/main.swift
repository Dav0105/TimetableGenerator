// The Swift Programming Language
// https://docs.swift.org/swift-book
import Foundation
import ArgumentParser
import DDKit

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
    // @Option(help: "Number of rooms available for scheduling.")
    // var numRooms: Int

    // @Option(help: "Number of timeslots available for scheduling.")
    // var numSlots: Int

    @Argument(help: "Path to the JSON containing course data.")
    var courseJSON: String

    func run() throws {
      // Try to read the input course model.
      guard let input = try? Data(contentsOf: URL(fileURLWithPath: courseJSON))
        else { fatalError("Couldn't read from '\(courseJSON)'!") }

      // Decode the input JSON
      let model = try CourseModel(fromJSON: input)
    
      model.getTimetables()
    }
  }
}
