/// Struct representing the JSON structure, that is used to build the CourseModel.
public struct JSONModel: Codable {
  /// The settings for the timetable generator.
  public var settings: Settings

  /// The list of courses to schedule.
  public var courses: [Course]

  public init(settings: Settings, courses: [Course]) {
    self.settings = settings
    self.courses = courses
  }
}