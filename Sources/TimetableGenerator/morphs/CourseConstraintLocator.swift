import DDKit

/// A morphism that locates and applies course constraints to a given MFDD (using CourseRoomSlotFilter).  
/// We check if a room:timeslot pair is already assigned to a course, 
/// and filter out the possibility of assigning the same room:timeslot pair to another course.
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

        // Query the cache
        // to see if the result of applying this morphism has already been computed
        if let result = cache[pointer] {
            return result
        }
        let result: ScheduleSet.Pointer
        
        var take: [ScheduleValue: ScheduleSet.Pointer] = [:]

        // Iterate through the childs in the "take" dict of the current node
        for (arc, child) in pointer.pointee.take {
            // Use the custom CourseRoomSlotFilter morphism that filters out already used room:timeslot pairs
            // TODO: Implement logic that traverses the MFDD (recursion)
            let filter = factory.morphisms.uniquify(CourseRoomSlotFilter(
                factory: factory,
                usedPairs: [arc]
            ))
            take[arc] = filter.apply(on: child)
        }
        
        // Generate the new MFDD node with the updated "take" dict
        result = factory.node(
            key: pointer.pointee.key,   // The key to the current node
            take: take,                 // Pointers to next nodes (childs)
            skip: factory.zero.pointer) // Pointer to the skip node (the node to go to if we skip this key)

        cache[pointer] = result // Cache the result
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