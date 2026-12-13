#!/bin/sh
# Exports both halves, front face down as printed, to stl/.
# Extra -D options are passed on to OpenSCAD, e.g.  ./build.sh -D tolerance=1.5
set -e
cd "$(dirname "$0")"
mkdir -p stl
for p in left right; do
    openscad -o "stl/rack_mount_$p.stl" -D "part=\"$p\"" "$@" rack_mount.scad 2>&1 |
        grep -E "^ECHO|WARNING|ERROR|Simple" || true
done
python3 tests/stl_tool.py info stl/rack_mount_left.stl stl/rack_mount_right.stl
