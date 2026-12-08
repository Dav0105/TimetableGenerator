import DDKit

public struct Scheduler {
    public static func getTimetables(
        numRooms: Int = 1,
        numSlots: Int = 2,
    ) {
        let courses: [Course] = [
            Course(id: 1, name: "202.1"),
            Course(id: 2, name: "202.2"),
            Course(id: 3, name: "301.1"),
        ]

        let timeslots = (0..<numSlots)
        let rooms = (0..<numRooms)

        let factory = MFDDFactory<ScheduleKey, ScheduleValue>()
        var mfdd = factory.encode(family: factory.one)

        // Initial timetables
        let insertionMorphs = courses.flatMap({ course in
            rooms.flatMap({ room in
                timeslots.map({ slot in
                    factory.morphisms.insert(
                        assignments: [
                            ScheduleKey(courseId: course.id, isRoom: true): ScheduleValue(
                                value: room, isRoom: true),
                            ScheduleKey(courseId: course.id, isRoom: false): ScheduleValue(
                                value: slot, isRoom: false),
                        ],
                    )
                })
            })
        })

        let initConfig = factory.morphisms.composition(of: insertionMorphs)
        mfdd = initConfig.apply(on: mfdd)
    }

    /// Prints the MFDD in a ✨ pretty ✨ human-readable format.
    public static func pwettyprint(mfdd: MFDD<ScheduleKey, ScheduleValue>) {
        for schedule in mfdd {
            for (assignment, value) in schedule.sorted(by: { a, b in a.key < b.key }) {
                print("\(assignment):\(value)", terminator: " -> ")
            }
            print("T")
        }
    }
}
