#!/bin/bash
# Small script that builds and generates the .perf file for flamegraph visualization.
# You can use websites such as https://www.speedscope.app/ or https://profiler.firefox.com to visualize the .perf file.
user="dav"

swift build -c release # -Xswiftc -g
cp .build/release/TimetableGenerator ./exec
sudo perf record -F 99 --call-graph dwarf -- ./exec generate ./Models/example.json
sudo perf script | swift-demangle > out.perf
sudo chown $user out.perf
sudo chown $user perf.data 