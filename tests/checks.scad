// Geometry for the automated checks in tests/run_checks.sh
//   openscad -D 'check="x_halves"' -o out.stl tests/checks.scad
include <../rack_mount.scad>
part = "none";
check = "fan";

if (check == "left") left_half();                 // in assembly position (not as printed)
else if (check == "right") right_half();
else if (check == "fan") fan_ghost();
else if (check == "devices") devices_ghost();
// the following must all be empty
else if (check == "x_halves") intersection() { left_half(); right_half(); }
else if (check == "x_left_fan") intersection() { left_half(); fan_ghost(0.02); }
else if (check == "x_right_fan") intersection() { right_half(); fan_ghost(0.02); }
else if (check == "x_left_devices") intersection() { left_half(); devices_ghost(0.02); }
else if (check == "x_right_devices") intersection() { right_half(); devices_ghost(0.02); }
// everything behind the panel must pass between the rack rails
else if (check == "x_rails") intersection() {
    union() { left_half(); right_half(); fan_ghost(); }
    for (s = [-1, 1]) translate([s * (rack_opening / 2 + 50), 50 + panel_t + 0.01, 0]) cube([100, 100, 400], center = true);
}
