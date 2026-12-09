import DDKit

/// A morphism that locates and applies course constraints to a given MFDD.  
/// We check if a room:timeslot pair is already assigned to a course, 
/// to remove the possibility of assigning the same room:timeslot pair to another course.
final class CourseConstraintLocator: Morphism {
    typealias DD = ScheduleSet

    /// The factory that creates the nodes handled by this morphism.
    public unowned let factory: ScheduleSet.Factory

    /// The morphism's cache.
    private var cache: [ScheduleSet.Pointer: ScheduleSet.Pointer] = [:]

    init(factory: ScheduleSet.Factory) {
        self.factory = factory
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
        
        var take = pointer.pointee.take.mapValues(apply(on:))
        var finalTake: [ScheduleValue: ScheduleSet.Pointer] = [:]

        for (arc, child) in pointer.pointee.take.mapValues(apply(on:)) {
            // Do something with each arc and child
            if arc.scheduleId == 0 {
                finalTake[arc] = apply(on: child)
            }
        }

        result = factory.node(
            key: pointer.pointee.key, // The key to the current node
            take: finalTake,               // Pointers to next nodes (childs)
            skip: apply(on: pointer.pointee.skip)) // Pointer where to go if the value isn't in the take list

        return result
    }

    public func hash(into hasher: inout Hasher) {
    }

    public static func == (
        lhs: CourseConstraintLocator,
        rhs: CourseConstraintLocator
    ) -> Bool {
        return lhs === rhs
    }
}