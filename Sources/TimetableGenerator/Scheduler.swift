import DDKit

public struct Scheduler {
    public static func getTimetables(courses: [Course], numRooms: Int = 3, numSlots: Int = 2) -> ScheduleSet {
        guard !courses.isEmpty 
            else { fatalError("No courses were provided.") }
        
        guard courses.count <= numRooms * numSlots
            else { fatalError("There aren't enough rooms or timeslots to schedule all courses.") }

        let timeslots = (0..<numSlots)
        let rooms = (0..<numRooms)

        let factory = MFDDFactory<ScheduleKey, ScheduleValue>()
        var mfdd = factory.encode(family: factory.one)

        // Initial timetables
        let insertionMorphs = courses.flatMap({ course in
            rooms.flatMap({ roomId in
                timeslots.map({ slotId in
                    factory.morphisms.insert(
                        assignments: [
                            ScheduleKey(courseId: course.id):ScheduleValue(scheduleId: slotId, roomId: roomId)
                        ],
                    )
                })
            })
        })

        let initConfig = factory.morphisms.composition(of: insertionMorphs)
        mfdd = initConfig.apply(on: mfdd)

        // pwettyprint(mfdd: mfdd)
        print(mfdd.count)

        let locator = CourseConstraintLocator(factory: factory)
        mfdd = locator.apply(on: mfdd)
    
        print("\nAfter applying course constraints:")
        // pwettyprint(mfdd: mfdd)
        print(mfdd.count)

        return mfdd
    }

    /// Prints the MFDD in a ✨ pretty ✨ human-readable format.
    public static func pwettyprint(mfdd: MFDD<ScheduleKey, ScheduleValue>) {
        guard !mfdd.isEmpty else {
            print("MFDD is empty :c")
            return
        }
        for schedule in mfdd {
            // Sort the schedule by courseId
            let sorted = schedule.sorted(by: { a, b in a.key < b.key })
            for (assignment, value) in sorted {
                print("\(assignment):\(value)", terminator: " -> ")
            }
            print("T")
        }
    }
}
