
/// MFDD key representing either a course or a timeslot attribution.
public struct ScheduleKey: Hashable {
    /// The course's unique identifier.
    public let courseId: Int

    /// Whether this key represents a room or timeslot.
    public let isRoom: Bool

    public init(courseId: Int, isRoom: Bool) {
        self.courseId = courseId
        self.isRoom = isRoom
    }
}

extension ScheduleKey: Comparable {
  public static func < (lhs: ScheduleKey, rhs: ScheduleKey) -> Bool {
    // We want to sort by those that are rooms first, then those who are timeslots
    // So we have for example (202.1:where) -> (202.1:when) -> (203.1:where) -> ...
    let left = Double(lhs.courseId) + (lhs.isRoom ? 0 : 0.5)
    let right = Double(rhs.courseId) + (rhs.isRoom ? 0 : 0.5)
    return left < right
  }
}

extension ScheduleKey: CustomStringConvertible {
    // String representation of the schedule key, for example, "202.1:where" or "202.1:when"
    public var description: String {
        return "{\(courseId):\(isRoom ? "where" : "when")}"
    }
}

/// MFDD arc representing either a room or timeslot attribution.
public struct ScheduleValue: Hashable {
    /// Room or timeslot ID.
    public let value: Int

    /// Tells if the value is for a room or a timeslot.
    public let isRoom: Bool
    
    public init(value: Int, isRoom: Bool) {
        self.value = value
        self.isRoom = isRoom
    }
}

extension ScheduleValue: CustomStringConvertible {
    // String representation of the schedule value, for example, "room(1)" or "timeslot(2)"
    public var description: String {
        return "{\(isRoom ? "room" : "timeslot")(\(value))}"
    }
}