// Cross sections of the assembly, for checking the design.
//   openscad -D 'cut="x"' -D at=-200 -o section.png tests/sections.scad
include <../rack_mount.scad>
part = "none";
cut = "y";      // normal of the cutting plane: "x", "y" or "z"
at = 60;        // position of the cutting plane

module view() {
    if (cut == "x") rotate([0, 0, 0]) rotate([90, 0, 90]) translate([-at, 0, 0]) children();          // shows (y, z)
    else if (cut == "y") rotate([-90, 0, 0]) translate([0, -at, 0]) children();    // shows (x, z), z down -> flipped below
    else translate([0, 0, -at]) children();                                        // shows (x, y)
}
module section() {
    if (cut == "x") projection(cut = true) rotate([0, -90, 0]) rotate([0, 0, -90]) translate([-at, 0, 0]) children();
    else if (cut == "y") mirror([0, 1, 0]) projection(cut = true) rotate([-90, 0, 0]) translate([0, -at, 0]) children();
    else projection(cut = true) translate([0, 0, -at]) children();
}
color("SteelBlue") section() left_half();
color("DarkOrange") section() right_half();
color("Gray") section() fan_ghost();
color("Silver") section() devices_ghost();
