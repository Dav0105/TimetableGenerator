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

_You can choose the output filename by using the optional `--output-path <PATH>` argument. By default, the result will be printed as `out.csv` in the same folder as the executable._

### JSON Import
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
            "name": "203.2",
            "duration": 2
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
- `duration`, the duration of the course in timeslots.
- `constraints`, an array containing `courseId`s that we do not want to schedule at the same time
  - For example if _course 1_ has a constraint on _course 2_, those two courses won't be scheduled at the same timeslots.

## Tests
To execute tests (which are in the `Tests` folder), run the following:
```bash
swift test
```

## Structure
The code is structured as follows: 
```sh
<root>
├─ Package.swift
├─ Generate FlameGraph.sh
├─ README.md
├─ Models
├─ Sources
│  └─ TimetableGenerator
│     ├─ CourseModel+Codable.swift
│     ├─ CourseModel.swift
│     ├─ main.swift
│     ├─ morphs
│     │  ├── CourseConstraintChecker.swift
│     │  └── CourseRoomSlotFilter.swift
│     ├─ structs
│     │  ├── Course.swift
│     │  ├── JSONModel.swift
│     │  ├── Schedule.swift
│     │  └── Settings.swift
│     └─ utils
│        ├─ CSV.swift
│        └─ Stopwatch.swift
└─ Tests
   └─ TimetableGeneratorTests
```

- `Models`: Contains JSON example inputs
- `Generate FlameGraph.sh`: Small script that executes `perf` to generate a `.perf` file with profiling info. The output can be visualized using a website such as https://www.speedscope.app/ or https://profiler.firefox.com.
- `Sources`: Code of the main app
  - `CourseModel.swift`: Model containing the code to generate the timetables.
  - `main.swift`: Entrypoint of the app
  - `morphs`: Contains custom morphisms used by the MFDD
  - `structs`: Structs and data classes used thoughout the app
  - `utils`: Utility classes, such as the CSV file generator
- `Tests`: Contains the unit tests
