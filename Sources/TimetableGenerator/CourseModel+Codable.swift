import Foundation

/// A decoding context, used by the decoders to track references.
public final class CourseDecodingContext {

  /// The courses that have been decoded so far.
  var decodedCourses: [Int: Course]

  /// Initializes a course decoding context.
  public init() {
    self.decodedCourses = [:]
  }

}

/// Extension to the Scheduler class to support decoding from JSON.
extension CourseModel {

  /// Initializes a course model from JSON data.
  public init(fromJSON data: Data) throws {
    let decoder = JSONDecoder()
    decoder.userInfo[CourseModel.decodingContext] = CourseDecodingContext()

    self = try decoder.decode(CourseModel.self, from: data)
  }

  /// The user info key that identifies decoding contexts.
  ///
  /// - Tag: CourseModel.decodingContext
  public static let decodingContext = CodingUserInfoKey(rawValue: "CourseDecodingContext")!

}