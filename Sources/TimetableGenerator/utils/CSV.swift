import FastCSV

/// Small utility to write a set of timetables to a CSV file.
struct CSV {
  let filePath: String
  let model: CourseModel

  init(filePath: String, model: CourseModel) {
    self.filePath = filePath
    self.model = model
  }

  /// Writes the provided timetables to a CSV file.
  func write(timetables: ScheduleSet) throws {
    // https://github.com/wombat2k/FastCSV#writing-csv
    let writer = try CSVWriter(toPath: filePath)

    let rooms = (0..<model.numRooms)
    let slots = (0..<model.numSlots)

    // Header
    var header = ["schId"]
    for s in slots {
      for r in rooms {
        let h = "s\(s)r\(r)"
        header.append(h)
      }
    }
    try writer.writeHeaders(header)

    // Schedules
    for (index, timetable) in timetables.enumerated() {
      var row: [String] = [String](repeating: "", count: header.count)
      // Schedule ID
      row[0] = "\(index)"

      for (key, value) in timetable.sorted(by: { a, b in a.key.courseId < b.key.courseId }) {
        let room = value.roomId
        let slot = value.scheduleId

        let courseObj = model.courses[key.courseId]!
        for durationOffset in (0..<courseObj.duration) {
          let colIndex = 1 + (slot + durationOffset) * model.numRooms + room
          let courseName = courseObj.name
          row[colIndex] = "\(courseName)"
        }
      }

      try writer.writeRow(row)
    }
    writer.close()
  }

  /// Writes the provided timetables to a CSV file,
  /// with a line for each room
  func writeByRoom(timetables: ScheduleSet, n: Int = 100_000) throws {
    // https://github.com/wombat2k/FastCSV#writing-csv
    let writer = try CSVWriter(toPath: filePath)

    let rooms = (0..<model.numRooms)
    let slots = (0..<model.numSlots)

    var header = ["schId", "room"]
    for s in slots {
      let h = "s\(s)"
      header.append(h)
    }
    try writer.writeHeaders(header)

    // Schedules
    for (index, timetable) in timetables.enumerated().prefix(n) {
      for r in rooms {
        var row: [String] = [String](repeating: "", count: header.count)
        // Schedule ID
        row[0] = "\(index)"
        row[1] = "\(r)"

        for (key, value) in timetable.sorted(by: { a, b in a.key.courseId < b.key.courseId }) {
          let room = value.roomId
          let slot = value.scheduleId

          if room == r {
            let courseObj = model.courses[key.courseId]!
            for durationOffset in (0..<courseObj.duration) {
              let colIndex = 2 + (slot + durationOffset)
              let courseName = courseObj.name
              row[colIndex] = "\(courseName)"
            }
          }
        }

        try writer.writeRow(row)
      }
    }

    writer.close()
  }
}