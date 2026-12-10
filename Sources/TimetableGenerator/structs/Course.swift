

/// Class representing a course.
public final class Course {
    /// The course's unique identifier.
    public let id: Int

    /// The course's name.
    public let name: String

    public init(id: Int, name: String) {
        self.id = id
        self.name = name
    }
}

extension Course: Hashable {

  public func hash(into hasher: inout Hasher) {
    hasher.combine(id)
  }

  public static func == (lhs: Course, rhs: Course) -> Bool {
    return lhs === rhs
  }

}