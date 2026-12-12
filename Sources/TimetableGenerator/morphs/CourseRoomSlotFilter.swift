import DDKit

/// Custom morphism that filters out already used room:timeslot pairs for a course in the MFDD.
final class CourseRoomSlotFilter: Morphism {
  typealias DD = ScheduleSet

  /// The factory that creates the nodes handles by this morphism.
  public unowned let factory: ScheduleSet.Factory

  /// The model containing the courses
  public let model: CourseModel

  /// List of already used room:timeslot pairs for the course.
  public let usedPairs: [ScheduleValue]

  /// The morphism's cache.
  private var cache: [ScheduleSet.Pointer: ScheduleSet.Pointer] = [:]

  init(factory: ScheduleSet.Factory, usedPairs: [ScheduleValue], model: CourseModel) {
    self.factory = factory
    self.usedPairs = usedPairs
    self.model = model
  }

  func apply(on pointer: ScheduleSet.Pointer) -> ScheduleSet.Pointer {
    // Check for trivial cases.
    guard !factory.isTerminal(pointer)
      else { return factory.one.pointer }

    // Query the cache.
    if let result = cache[pointer] {
      return result
    }
    let result: ScheduleSet.Pointer

    // Iterate on each child node in the "take" dictionary of the current node
    var take: [ScheduleValue: ScheduleSet.Pointer] = [:]

    // Get the current course
    let currCourse = model.courses[pointer.pointee.key.courseId]!
    
    for (arc, child) in pointer.pointee.take.mapValues(apply(on:)) {
      // Only take child nodes where room:timeslot pair is not already used
      if !usedPairs.contains(arc) {
        take[arc] = CourseRoomSlotFilter(
          factory: factory,
          usedPairs: usedPairs + [arc],
          model: model
        ).apply(on: child)
      }
    }

    result = factory.node(
      key: pointer.pointee.key,
      take: take,
      skip: factory.zero.pointer)

    cache[pointer] = result
    return result
  }

  public func hash(into hasher: inout Hasher) {
    hasher.combine(usedPairs)
  }

  static func == (lhs: CourseRoomSlotFilter, rhs: CourseRoomSlotFilter) -> Bool {
    return (lhs.usedPairs == rhs.usedPairs)
  }
}