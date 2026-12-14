import DDKit

// A schedule is a mapping from courses to room:timeslot pairs
// For example a schedule looks like this:
// Key: Course 1, Value: (Room 1, Timeslot 1)

public typealias ScheduleSet = MFDD<ScheduleKey, ScheduleValue>

/// MFDD key representing a course.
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
  /// The value is stored as a single Int64, with upper 32 bits for 
  /// scheduleId and lower 32 bits for roomId
  private let value: Int64

  /// The first schedule ID (timeslot) of the arc.  
  /// To get all timeslots, add the course's duration to this value,
  /// such as: `(scheduleId + course.duration - 1)`
  public var scheduleId: Int { Int(value >> 32) }

  /// The room ID of the arc.
  public var roomId: Int { Int((value << 32) >> 32) }

  public init(scheduleId: Int, roomId: Int) {
    self.value = Int64(scheduleId << 32) | Int64(roomId)
  }
}

extension ScheduleValue: CustomStringConvertible {
  // String representation of the schedule value, for example, "{slot(1):room(2)}"
  public var description: String {
    return "{slot(\(scheduleId)):room(\(roomId))}"
  }
}