import FastCSV

struct CSV {
  let filePath: String
  let model: CourseModel

  init(filePath: String, model: CourseModel) {
    self.filePath = filePath
    self.model = model
  }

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
        
        let colIndex = 1 + (room * model.numRooms) + slot
        let courseName = model.courses[key.courseId]!.name
        row[colIndex] = "\(courseName)"
      }

      try writer.writeRow(row)
    }
    writer.close()
  }
}