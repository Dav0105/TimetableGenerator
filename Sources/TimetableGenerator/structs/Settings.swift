/// A struct representing the settings for the timetables.
public struct Settings: Codable {
  /// Number of rooms to use for the scheduling
  public var numRooms: Int

  /// Number of available timeslots to use for the scheduling
  public var numSlots: Int

  public init(numRooms: Int, numSlots: Int) {
    self.numRooms = numRooms
    self.numSlots = numSlots
  }

  /// Keys that we want to decode from the JSON
  public enum CodingKeys: String, CodingKey {
    case numRooms
    case numSlots
  }
}