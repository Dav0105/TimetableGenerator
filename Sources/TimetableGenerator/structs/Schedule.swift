import DDKit 

// A schedule is a mapping from courses to room:timeslot pairs
// For example a schedule looks like this:
// Key: Course 1, Value: (Room 1, Timeslot 1)

public typealias ScheduleSet = MFDD<ScheduleKey, ScheduleValue>

/// MFDD key representing either a course or a timeslot attribution.
public struct ScheduleKey: Hashable {
    /// The course's unique identifier.
    public let courseId: Int

    public init(courseId: Int) {
        self.courseId = courseId
    }
}

extension ScheduleKey: Comparable {
  public static func < (lhs: ScheduleKey, rhs: ScheduleKey) -> Bool {
    // Sort by courseId
    let left = lhs.courseId
    let right = rhs.courseId
    return left < right
  }
}

extension ScheduleKey: CustomStringConvertible {
    // String representation of the schedule key
    public var description: String {
        return "{\(courseId)}"
    }
}

/// MFDD arc representing either a room or timeslot attribution.
public struct ScheduleValue: Hashable {
    /// Room and timeslot IDs.
    private let value: [Int]

    public var scheduleId: Int { value[0] }
    public var roomId: Int { value[1] }
    
    public init(scheduleId: Int, roomId: Int) {
        self.value = [scheduleId, roomId]
    }
}

extension ScheduleValue: CustomStringConvertible {
    // String representation of the schedule value, for example, "{slot(1):room(2)}"
    public var description: String {
        return "{slot(\(scheduleId)):room(\(roomId))}"
    }
}