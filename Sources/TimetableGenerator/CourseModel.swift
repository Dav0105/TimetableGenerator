import DDKit
import Foundation

/// Represents a model containing courses, rooms and timeslots for scheduling.
public struct CourseModel: Codable {

  /// The courses contained in this model.
  public let courses: [Int: Course]

  /// The number of rooms available for scheduling.
  public let numRooms: Int

  /// The number of timeslots available for scheduling.
  public let numSlots: Int

  /// Initializes a course model with a set of courses.
  public init(courses: [Course], numRooms: Int, numSlots: Int) {
    let courseDict = Dictionary(
      uniqueKeysWithValues: courses.map { ($0.id, $0) }
    )
    
    // Add constraint to the other course, to ensure that if _course A_ has a constraint on _course B_
    // then _course B_ also has a constraint on _course A_.
    for (id, course) in courseDict {
      for constraintId in course.constraints {
        let constraintCourse = courseDict[constraintId]

        // Check if the course linked to that constraint ID exists
        if constraintCourse == nil {
          fatalError("Course \(id) has a constraint on course \(constraintId), but that course does not exist.")
        }

        // Check if the course has a constraint on itself
        if constraintCourse!.id == id {
          fatalError("Course \(id) has a constraint on itself.")
        }
        
        // Check if the constraint has already been added
        if !constraintCourse!.constraints.contains(id) {
          constraintCourse?.constraints.append(id)
        }
      }
    }

    self.courses = courseDict
    self.numRooms = numRooms
    self.numSlots = numSlots
  }

  /// Initializes a course model from a decoder.
  public init(from decoder: Decoder) throws {
    let container = try decoder.singleValueContainer()
    let json = try container.decode(JSONModel.self)

    self.init(courses: json.courses, numRooms: json.settings.numRooms, numSlots: json.settings.numSlots)
  }

  /// Returns a MFDD representing all possible timetables.
  public func getTimetables(factory: ScheduleSet.Factory)
    -> ScheduleSet
  {
    guard !courses.isEmpty
      else { fatalError("No courses were provided.") }

    guard courses.count <= numRooms * numSlots
      else { fatalError("There aren't enough rooms or timeslots to schedule all courses.") }

    let timeslots = (0..<numSlots)
    let rooms = (0..<numRooms)

    var mfdd = factory.encode(family: factory.one)

    // Initial timetables
    let insertionMorphs = courses.values.flatMap({ course in
      rooms.flatMap({ roomId in
        timeslots.map({ slotId in
          factory.morphisms.insert(
            assignments: [
              ScheduleKey(courseId: course.id): ScheduleValue(
                scheduleId: slotId, roomId: roomId)
            ],
          )
        })
      })
    })
    let initConfig = factory.morphisms.composition(of: insertionMorphs)
    mfdd = initConfig.apply(on: mfdd)
    // print("Generated \(mfdd.count) initial values.")

    // Filter timetables
    let roomSlotFilter = factory.morphisms.uniquify(
      CourseRoomSlotFilter(
        factory: factory,
        usedPairs: [],
        model: self
      )
    )
    mfdd = roomSlotFilter.apply(on: mfdd)

    // Check if there is any constraint 
    let hasConstraints: Bool = courses.map { (_, course) in
      !course.constraints.isEmpty
    }.contains(true)

    // Apply course constraints if there are any
    if hasConstraints {
      let constraintFilter = factory.morphisms.uniquify(
        CourseConstraintChecker(
          factory: factory,
          model: self,
          constraintsToCheck: [:]
        )
      )
      mfdd = constraintFilter.apply(on: mfdd)
    }

    return mfdd
  }
}
