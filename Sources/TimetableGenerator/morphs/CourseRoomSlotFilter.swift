import DDKit

/// Custom morphism that filters out already used room:timeslot pairs for a course in the MFDD.
final class CourseRoomSlotFilter: Morphism {
  typealias DD = ScheduleSet

  /// The factory that creates the nodes handles by this morphism.
  public unowned let factory: ScheduleSet.Factory

  /// The model containing the courses
  public let model: CourseModel

  /// List of already used room:timeslot pairs for the course.
  public var usedPairs: Set<ScheduleValue>

  /// The morphism's cache.
  private var cache: [ScheduleSet.Pointer: ScheduleSet.Pointer] = [:]

  init(factory: ScheduleSet.Factory, usedPairs: Set<ScheduleValue>, model: CourseModel) {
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

    let course = model.courses[pointer.pointee.key.courseId]!

    // Iterate on each child node in the "take" dictionary of the current node
    var take: [ScheduleValue: ScheduleSet.Pointer] = [:]
    
    for (arc, child) in pointer.pointee.take.mapValues(apply(on:)) {
      // Generate pairs based on the course duration
      let coursePairs = (0..<course.duration).map({ offset in
        ScheduleValue(scheduleId: arc.scheduleId + offset, roomId: arc.roomId)
      })
      let isInBounds = (arc.scheduleId + (course.duration - 1) < model.numSlots)
      // https://stackoverflow.com/questions/37299385/swift-determine-if-array1-contains-at-least-one-object-from-array2
      // Only take child nodes where room:timeslot pair is not already used
      // and check if the course fits the remaining slots
      if !coursePairs.contains(where: { usedPairs.contains($0) }) && isInBounds {
        // Add the current room:timeslot pair to the usedPairs set
        let newUsedPairs = usedPairs.union(coursePairs)
        take[arc] = CourseRoomSlotFilter(
          factory: factory,
          usedPairs: newUsedPairs,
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