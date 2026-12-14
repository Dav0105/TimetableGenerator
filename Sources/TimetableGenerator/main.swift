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
    @Option(help: "Path where the CSV output will be written.")
    var outputPath: String = "out.csv"

    @Argument(help: "Path to the JSON containing course data.")
    var courseJSON: String

    func run() throws {
      // Try to read the input course model.
      guard let input = try? Data(contentsOf: URL(fileURLWithPath: courseJSON))
        else { fatalError("Couldn't read from '\(courseJSON)'!") }

      
      // Decode the input JSON
      let model = try CourseModel(fromJSON: input)
    
      // Generate the timetables
      let factory = ScheduleSet.Factory()
      var mfdd: ScheduleSet = factory.zero
      let elapsedTime = measure {
        mfdd = model.getTimetables(factory: factory)
      }

      // printByCourse(mfdd: mfdd)
      print("Took \(elapsedTime.humanFormat) seconds to read and generate \(mfdd.count) timetables.")

      // Write to CSV
      let csvWriter = CSV(filePath: outputPath, model: model)
      try csvWriter.writeByRoom(timetables: mfdd)
      print("Successfully wrote \(mfdd.count) timetables to '\(outputPath)'.")
    }
  }
}

/// Prints the MFDD sorted by course.
public func printByCourse(mfdd: MFDD<ScheduleKey, ScheduleValue>) {
  guard !mfdd.isEmpty else {
    print("MFDD is empty :c")
    return
  }
  for schedule in mfdd {
    // Sort the schedule by courseId
    let sorted = schedule.sorted(by: { a, b in a.key < b.key })
    for (assignment, value) in sorted {
      print("\(assignment):\(value)", terminator: " -> ")
    }
    print("T")
  }
}

/// Print the MFDD sorted by timeslot.
public func printBySlot(mfdd: MFDD<ScheduleKey, ScheduleValue>) {
  guard !mfdd.isEmpty else {
    print("MFDD is empty :c")
    return
  }
  for schedule in mfdd {
    // Sort the schedule by slotId
    let sorted = schedule.sorted(by: { a, b in a.value.scheduleId < b.value.scheduleId })
    for (assignment, value) in sorted {
      print("\(assignment):\(value)", terminator: " -> ")
    }
    print("T")
  }
}
