import Testing
@testable import TimetableGenerator

@Test func testWithNoConstraints() async throws {
    let inputJSON = """
    {
        "settings": {
            "numRooms": 2,
            "numSlots": 2
        },
        "courses": [
            {
                "id": 1,
                "name": "203.1"
            },
            {
                "id": 2,
                "name": "203.2"
            }
        ]
    }
    """.data(using: .utf8)

    let model = try CourseModel(fromJSON: inputJSON!)
    let factory = ScheduleSet.Factory()

    let result = model.getTimetables(factory: factory)

    #expect(result.count == 12, "Expected 12 timetables, but got \(result.count)")
}

@Test func testWithConstraints() async throws {
    let inputJSON = """
    {
        "settings": {
            "numRooms": 2,
            "numSlots": 2
        },
        "courses": [
            {
                "id": 1,
                "name": "203.1",
                "constraints": [2]
            },
            {
                "id": 2,
                "name": "203.2"
            }
        ]
    }
    """.data(using: .utf8)

    let model = try CourseModel(fromJSON: inputJSON!)
    let factory = ScheduleSet.Factory()

    let result = model.getTimetables(factory: factory)
    
    // 16 - 8 (same slot) = 8
    #expect(result.count == 8, "Expected 8 timetables, but got \(result.count)")
}

@Test func testWithDuration() async throws {
    let inputJSON = """
    {
        "settings": {
            "numRooms": 1,
            "numSlots": 3
        },
        "courses": [
            {
                "id": 1,
                "name": "203.1",
                "duration": 2
            },
            {
                "id": 2,
                "name": "203.2"
            }
        ]
    }
    """.data(using: .utf8)

    let model = try CourseModel(fromJSON: inputJSON!)
    let factory = ScheduleSet.Factory()

    let result = model.getTimetables(factory: factory)
    
    // Check that course1.slot = 0 and course2.slot = 1 is not present in the result
    #expect(!result.contains([
        ScheduleKey(courseId: 1): ScheduleValue(scheduleId: 0, roomId: 0), ScheduleKey(courseId: 2): ScheduleValue(scheduleId: 1, roomId: 0)
    ]), "Expected that course1 and course 2 do not overlap the same timeslots, but did")
    #expect(result.count == 2, "Expected 2 timetables, but got \(result.count)")
}

@Test func testWithDuration2() async throws {
    let inputJSON = """
    {
        "settings": {
            "numRooms": 1,
            "numSlots": 5
        },
        "courses": [
            {
                "id": 1,
                "name": "203.1",
                "duration": 3
            },
            {
                "id": 2,
                "name": "203.2",
                "duration": 2
            }
        ]
    }
    """.data(using: .utf8)

    let model = try CourseModel(fromJSON: inputJSON!)
    let factory = ScheduleSet.Factory()

    let result = model.getTimetables(factory: factory)
    
    // Check that course1.slot = 0 and course2.slot = 1 is not present in the result
    #expect(!result.contains([
        ScheduleKey(courseId: 1): ScheduleValue(scheduleId: 0, roomId: 0), ScheduleKey(courseId: 2): ScheduleValue(scheduleId: 1, roomId: 0)
    ]), "Expected that course1 and course 2 do not overlap the same timeslots, but did")
    
    // Check that course1.slot = 0 and course2.slot = 2 is not present in the result
    #expect(!result.contains([
        ScheduleKey(courseId: 1): ScheduleValue(scheduleId: 0, roomId: 0), ScheduleKey(courseId: 2): ScheduleValue(scheduleId: 2, roomId: 0)
    ]), "Expected that course1 and course 2 do not overlap the same timeslots, but did")
}

@Test func testWithDurationAndConstraints() async throws {
    let inputJSON = """
    {
        "settings": {
            "numRooms": 2,
            "numSlots": 3
        },
        "courses": [
            {
                "id": 1,
                "name": "203.1",
                "constraints": [2],
                "duration": 2
            },
            {
                "id": 2,
                "name": "203.2"
            }
        ]
    }
    """.data(using: .utf8)

    let model = try CourseModel(fromJSON: inputJSON!)
    let factory = ScheduleSet.Factory()

    let result = model.getTimetables(factory: factory)
    
    // Check that course1.slot = 0 and course2.slot = 1 is not present in the result
    #expect(!result.contains([
        ScheduleKey(courseId: 1): ScheduleValue(scheduleId: 0, roomId: 0), ScheduleKey(courseId: 2): ScheduleValue(scheduleId: 1, roomId: 1)
    ]), "Expected that course1 and course 2 do not overlap the same timeslots, but did")
}

@Test func testWithDurationAndConstraints2() async throws {
    let inputJSON = """
    {
        "settings": {
            "numRooms": 2,
            "numSlots": 3
        },
        "courses": [
            {
                "id": 1,
                "name": "203.1",
                "constraints": [2],
                "duration": 2
            },
            {
                "id": 2,
                "name": "203.2",
                "duration": 2
            }
        ]
    }
    """.data(using: .utf8)

    let model = try CourseModel(fromJSON: inputJSON!)
    let factory = ScheduleSet.Factory()

    let result = model.getTimetables(factory: factory)
    
    // Impossible to schedule both courses
    #expect(result.count == 0, "Expected 0 timetables, but got \(result.count)")
}

@Test func testWithMultipleConstraintsAndDuration() async throws {
    let inputJSON = """
    {
        "settings": {
            "numRooms": 2,
            "numSlots": 3
        },
        "courses": [
            {
                "id": 1,
                "name": "203.1",
                "constraints": [2, 3],
                "duration": 2
            },
            {
                "id": 2,
                "name": "203.2",
            },
            {
                "id": 3,
                "name": "203.2",
            }
        ]
    }
    """.data(using: .utf8)

    let model = try CourseModel(fromJSON: inputJSON!)
    let factory = ScheduleSet.Factory()

    let result = model.getTimetables(factory: factory)
    
    // Check that course1.slot and course2.slot do not overlap
    #expect(!result.contains([
        ScheduleKey(courseId: 1): ScheduleValue(scheduleId: 0, roomId: 0), ScheduleKey(courseId: 2): ScheduleValue(scheduleId: 0, roomId: 1)
    ]), "Expected that course1 and course 2 do not overlap the same timeslots, but did")
    #expect(!result.contains([
        ScheduleKey(courseId: 1): ScheduleValue(scheduleId: 0, roomId: 0), ScheduleKey(courseId: 2): ScheduleValue(scheduleId: 1, roomId: 1)
    ]), "Expected that course1 and course 2 do not overlap the same timeslots, but did")

    // Check that course1.slot and course3.slot do not overlap
    #expect(!result.contains([
        ScheduleKey(courseId: 1): ScheduleValue(scheduleId: 0, roomId: 0), ScheduleKey(courseId: 3): ScheduleValue(scheduleId: 0, roomId: 1)
    ]), "Expected that course1 and course 3 do not overlap the same timeslots, but did")
    #expect(!result.contains([
        ScheduleKey(courseId: 1): ScheduleValue(scheduleId: 0, roomId: 0), ScheduleKey(courseId: 3): ScheduleValue(scheduleId: 1, roomId: 1)
    ]), "Expected that course1 and course 3 do not overlap the same timeslots, but did")
}