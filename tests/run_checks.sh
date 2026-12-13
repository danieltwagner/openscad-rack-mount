#!/bin/sh
# Geometry checks: both halves must be valid solids that fit the printer, and
# nothing may overlap (halves, devices, fan, rack rails).
# Extra -D options are passed on to OpenSCAD, e.g.  tests/run_checks.sh -D fan_tilt=15
cd "$(dirname "$0")/.."
mkdir -p build
fail=0

for c in left right fan devices; do
    out=$(openscad -o "build/chk_$c.stl" -D "check=\"$c\"" "$@" tests/checks.scad 2>&1)
    if echo "$out" | grep -q "Simple: *yes" && ! echo "$out" | grep -q "WARNING\|ERROR"; then
        echo "PASS  $c is a valid solid"
    else
        echo "FAIL  $c"; echo "$out" | grep "WARNING\|ERROR\|Simple"; fail=1
    fi
done
for c in x_halves x_left_fan x_right_fan x_left_devices x_right_devices x_rails; do
    out=$(openscad -o "build/chk_$c.stl" -D "check=\"$c\"" "$@" tests/checks.scad 2>&1)
    if echo "$out" | grep -q "top level object is empty"; then
        echo "PASS  $c: no overlap"
    else
        echo "FAIL  $c: parts overlap"; echo "$out" | grep "WARNING\|ERROR"; fail=1
    fi
done
python3 tests/stl_tool.py info build/chk_left.stl build/chk_right.stl || fail=1
exit $fail
