import Foundation

/// Class representing a course.
public final class Course: Codable {

  /// The course's unique identifier.
  public let id: Int

  /// The course's name.
  public let name: String

  /// The course's duration in slots.
  public let duration: Int

  /// Ids of the course's constraints.  
  /// A constraint is a course that cannot be scheduled in the same timeslot as this course.
  public var constraints: [Int]

  public init(id: Int, name: String, constraints: [Int] = [], duration: Int = 1) {
    self.id = id
    self.name = name
    self.constraints = constraints
    self.duration = duration
  }

  /// Init that the JSONDecoder uses
  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.id = try container.decode(Int.self, forKey: .id)
    self.name = try container.decode(String.self, forKey: .name)
    // If the key isn't present in the JSON, default the constraints to an empty array (no constraints)
    self.constraints = try container.decodeIfPresent([Int].self, forKey: .constraints) ?? []
    // If the key isn't present in the JSON, default the duration to 1 slot
    self.duration = try container.decodeIfPresent(Int.self, forKey: .duration) ?? 1
  }

  /// Keys that we want to decode from the JSON
  public enum CodingKeys: String, CodingKey {
    case id
    case name
    case constraints
    case duration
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