# TimetableGenerator
Small app that uses Map Family Decision Diagrams to generate timetables for courses.

## Usage

```bash
swift run TimetableGenerator generate ./Models/example.json
```

To run in without debug:
```bash
swift run -c release TimetableGenerator generate ./Models/example.json
```

## JSON Import
Here is a small example of how the input JSON file should look like:
```json
{
    "settings": {
        "numRooms": 2,
        "numSlots": 4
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
```
For settings:
- `numRooms` contains the number of rooms that are available to schedule.
- `numSlots` corresponds to the amount of available timeslots in a week.

For courses, in each course:
- `id`, the **unique** identifier of the course
- `name`, a human readable name for the course
- `constraints`, an array containing `courseId`s that we do not want to schedule at the same time
  - For example if _course 1_ has a constraint on _course 2_, those two courses won't be scheduled at the same timeslots.