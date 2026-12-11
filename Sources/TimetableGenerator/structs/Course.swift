import Foundation

/// Class representing a course.
public final class Course: Codable {

  /// The course's unique identifier.
  public let id: Int

  /// The course's name.
  public let name: String

  public init(id: Int, name: String) {
    self.id = id
    self.name = name
  }

  /// Keys that we want to decode from the JSON
  public enum CodingKeys: String, CodingKey {
    case id
    case name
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