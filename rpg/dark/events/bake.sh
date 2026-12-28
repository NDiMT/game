#!/bin/sh
# dark/events/bake.sh [name ...]   dark/events/sdf/<name>.json -> dark/events/mesh/<name>.json, with the mesher of dark/things/bake
cd "$(dirname "$0")" && mkdir -p .b && sed 's/\["things","magic"\]/["events"]/' ../things/bake/bake.mjs > .b/b.mjs && timeout 200 node .b/b.mjs "$@"; rm -rf .b
