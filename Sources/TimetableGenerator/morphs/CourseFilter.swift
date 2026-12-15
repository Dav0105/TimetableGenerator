import DDKit

/// Custom morphism that filters out already used room:timeslot pairs for a course in the MFDD, 
/// and checks for constraints between courses.
final class CourseFilter: Morphism {
  typealias DD = ScheduleSet

  /// The factory that creates the nodes handles by this morphism.
  public unowned let factory: ScheduleSet.Factory

  /// The model containing the courses
  public let model: CourseModel

  /// List of already used room:timeslot pairs for the course.
  public var usedPairs: Set<ScheduleValue>

  /// Dictionary of `courseId:[schedules]` to check, 
  /// representing the constraints  
  /// If the value is `nil`, the constraint checking will be skipped.
  public var constraintsToCheck: [Int: Set<Int>]?

  /// The morphism's cache.
  private var cache: [ScheduleSet.Pointer: ScheduleSet.Pointer] = [:]

  init(factory: ScheduleSet.Factory, model: CourseModel, usedPairs: Set<ScheduleValue>, constraintsToCheck: [Int: Set<Int>]? = nil) {
    self.factory = factory
    self.usedPairs = usedPairs
    self.model = model
    self.constraintsToCheck = constraintsToCheck
  }

  func apply(on pointer: ScheduleSet.Pointer) -> ScheduleSet.Pointer {
    // Check for trivial cases.
    guard !factory.isTerminal(pointer)
      else { return pointer }

    // Query the cache.
    if let result = cache[pointer] {
      return result
    }
    let result: ScheduleSet.Pointer

    let course = model.courses[pointer.pointee.key.courseId]!

    // Iterate on each child node in the "take" dictionary of the current node
    var take: [ScheduleValue: ScheduleSet.Pointer] = [:]
    
    for (arc, child) in pointer.pointee.take {
      // Generate pairs based on the course duration
      let coursePairs = (0..<course.duration).map({ offset in
        ScheduleValue(scheduleId: arc.scheduleId + offset, roomId: arc.roomId)
      })

      var newConstraintsToCheck: [Int: Set<Int>]?
      // If there are no constraints, 
      if constraintsToCheck != nil {
        // Verify constraints for the current course
        if let currConstraints = constraintsToCheck![course.id] {
          // Fetch schedulesIds used by the course
          let scheduleIds = arc.scheduleId ..< arc.scheduleId + course.duration

          if currConstraints.intersection(scheduleIds).count > 0 {
            // If the current scheduleId is in the constraints, drop this arc
            continue
          }
        }

        newConstraintsToCheck = constraintsToCheck!
        // Add new constraints to check for the next course
        if !course.constraints.isEmpty {
          let coursesToCheck = course.constraints
          for c in coursesToCheck {
            // Add only constraints for courses with a higher id than the current course
            // (To avoid checking constraints for courses that have already been scheduled)
            if (c > course.id) {
              if newConstraintsToCheck![c] == nil {
                newConstraintsToCheck![c] = []
              }
              // Fetch schedulesIds used by the course
              let scheduleIds = Set(arc.scheduleId ..< arc.scheduleId + course.duration)
              // Insert elements into the set for the course c
              newConstraintsToCheck![c]?.formUnion(scheduleIds)
            }
          }
        }
      }

      let isInBounds = (arc.scheduleId + (course.duration - 1) < model.numSlots)
      // https://stackoverflow.com/questions/37299385/swift-determine-if-array1-contains-at-least-one-object-from-array2
      // Only take child nodes where room:timeslot pair is not already used
      // and check if the course fits the remaining slots
      if !coursePairs.contains(where: { usedPairs.contains($0) }) && isInBounds {
        // Add the current room:timeslot pair to the usedPairs set
        let newUsedPairs = usedPairs.union(coursePairs)
        take[arc] = CourseFilter(
          factory: factory,
          model: model,
          usedPairs: newUsedPairs,
          constraintsToCheck: newConstraintsToCheck,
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
    hasher.combine(constraintsToCheck)
  }

  static func == (lhs: CourseFilter, rhs: CourseFilter) -> Bool {
    return (lhs.usedPairs == rhs.usedPairs)
      && (lhs.constraintsToCheck == rhs.constraintsToCheck)
  }
}