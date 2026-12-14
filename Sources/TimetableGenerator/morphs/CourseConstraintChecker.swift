import DDKit

final class CourseConstraintChecker: Morphism {
  typealias DD = ScheduleSet

  /// The factory that creates the nodes handled by this morphism.
  public unowned let factory: ScheduleSet.Factory

  /// The model containing the courses
  public let model: CourseModel

  /// Dictionnary of `courseId:[schedules]` to check
  /// representing the constraints
  public var constraintsToCheck: [Int: Set<Int>]

  /// The morphism's cache.
  private var cache: [ScheduleSet.Pointer: ScheduleSet.Pointer] = [:]

  init(factory: ScheduleSet.Factory, model: CourseModel, constraintsToCheck: [Int: Set<Int>]) {
    self.factory = factory
    self.model = model
    self.constraintsToCheck = constraintsToCheck
  }

  func apply(on pointer: ScheduleSet.Pointer) -> ScheduleSet.Pointer {
    // Check for trivial cases.
    guard !factory.isTerminal(pointer)
      else { return pointer }

    // Query the cache
    if let result = cache[pointer] {
      return result
    }
    let result: ScheduleSet.Pointer

    // Add new constraints to check for the next course
    let course = model.courses[pointer.pointee.key.courseId]!

    var take: [ScheduleValue: ScheduleSet.Pointer] = [:]
    for (arc, child) in pointer.pointee.take {
      // Verify constraints for the current course
      if let currConstraints = constraintsToCheck[course.id] {
        // Fetch schedulesIds used by the course
        let scheduleIds = Set(arc.scheduleId ..< arc.scheduleId + course.duration)
        if scheduleIds.intersection(currConstraints).count > 0 {
          // If the current scheduleId is in the constraints, drop this arc
          continue
        }
      }

      var newConstraintsToCheck = constraintsToCheck
      // Add new constraints to check for the next course
      if !course.constraints.isEmpty {
        // print("Course \(course.id) has constraints: \(course.constraints)")
        let coursesToCheck = course.constraints
        for c in coursesToCheck {
          // Add only constraints for courses with a higher id than the current course
          // (To avoid checking constraints for courses that have already been scheduled)
          if (c > course.id) {
            if newConstraintsToCheck[c] == nil {
              newConstraintsToCheck[c] = []
            }
            // Fetch schedulesIds used by the course
            let scheduleIds = Set(arc.scheduleId ..< arc.scheduleId + course.duration)
            // Insert elements into the set for the course c
            newConstraintsToCheck[c]?.formUnion(scheduleIds)
          }
        }
        // print("New constraints: \(newConstraintsToCheck)")
      }

      take[arc] = CourseConstraintChecker(
        factory: factory, 
        model: model, 
        constraintsToCheck: newConstraintsToCheck
      ).apply(on: child)
    }

    result = factory.node(
      key: pointer.pointee.key,
      take: take,
      skip: factory.zero.pointer)

    cache[pointer] = result
    return result
  }

  public func hash(into hasher: inout Hasher) {
    hasher.combine(constraintsToCheck)
  }

  public static func == (
    lhs: CourseConstraintChecker,
    rhs: CourseConstraintChecker
  ) -> Bool {
    return lhs === rhs 
    && lhs.constraintsToCheck == rhs.constraintsToCheck
  }
}