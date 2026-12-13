// ============================================================================
//  19" 1U side-by-side rack mount for two devices without rack ears
//
//  * two hex-ventilated cages behind a 1U front panel
//  * all four sides of both cages perforated, with an open air gap between them
//  * split into two halves that each fit a 256 mm bed (Bambu Lab P1S),
//    joined by a tongue-and-fork joint clamped with two vertical M4 screws
//  * closed "torsion boxes" between rack ears and cages against sagging
//  * hanger for an 80 mm fan on the left, blowing across and slightly up
//
//  Coordinates:  X across the rack (0 = panel centre, + = right, seen from
//                the front), Y depth (0 = front face, + = towards the rear),
//                Z up (0 = bottom edge of the panel).
//
//  Every feature is a prism along Y or a wall that is vertical when the part
//  lies front-face-down, so both halves print without supports.
//
//  Written for OpenSCAD 2021.01 or newer.
// ============================================================================

/* [Output] */
// What to generate
part = "assembly"; // [assembly:Assembly preview, left:Left half, right:Right half, plate:Both halves as printed]
// Lay the left/right half front-face-down, as it is printed
print_orientation = true;
// Assembly preview: show the devices
show_devices = true;
// Assembly preview: show the fan
show_fan = true;
// Assembly preview: pull the two halves apart by this much
explode = 0;

/* [Devices - measured sizes] */
// Left device [width, height, depth]
left_dev = [168.5, 33, 94.5];
// Right device [width, height, depth]
right_dev = [190.5, 29.5, 116];
// Extra room added to EVERY measured dimension (1 = +1 mm on width, height and depth)
tolerance = 1.0;

/* [Cages] */
// Thickness of the cage walls
wall_t = 3;
// Vertical position of the devices in the panel
cage_valign = "center"; // [center:Centred in the panel, bottom:Sitting on the bottom]
// How far the device front sits behind the panel front face
front_recess = 0;
// Lip around the panel opening that keeps the device from sliding out the front (0 = full opening, device goes in from the front)
front_lip = 0;
// Stop at the rear of each cage
back_stop = "corners"; // [corners:Tabs in the four corners, strap:Vertical strap across the middle, none:None - device can go in from the rear]
// Width of the strap
back_stop_w = 20;
// Leg length of the corner tabs
back_stop_corner = 8;
// Thickness of the rear stop
back_stop_t = 3;
// Lead-in chamfer around the panel openings (also absorbs elephant's foot)
opening_chamfer = 0.8;

/* [Ventilation] */
hex_enable = true;
// Hexagon size across flats
hex_d = 8;
// Web between hexagons
hex_web = 3;
// Solid border around each perforated face
hex_margin = 4;
// Solid border above and below the perforation of the side walls (small, to fit as many rows as possible)
hex_side_margin = 1.5;

/* [Front panel and rack - EIA-310] */
panel_w = 482.6;
// 1U = 44.45, minus the usual clearance
panel_h = 43.66;
panel_t = 3;
panel_corner_r = 1.5;
// Horizontal distance between the rack screw columns
rack_hole_pitch = 465.1;
// Clear opening between the rack rails
rack_opening = 450;
// Gap kept between the rails and everything behind the panel (each side)
side_clearance = 2;
// Rack screw clearance (6.6 = M6, 5.5 = M5 / 10-32)
rack_slot_d = 6.6;
// Length of the rack screw slots
rack_slot_l = 10;
ear_holes = "all"; // [all:All three holes, outer:Top and bottom only]

/* [Stiffening] */
// Depth (from the front face) of the closed torsion boxes between ears and cages
ear_box_depth = 18;

/* [Centre joint] */
// X position of the joint centre. Shifts everything sideways; trades fan space against the width of the left half
joint_x = 1.5;
// Width of the interleaved tongue/fork zone = air gap between the two cages (needs room for nut and washer)
joint_w = 14;
// Depth of the joint block, from the front face. Behind it the inner cage walls are perforated and the gap between the cages is open
joint_depth = 36;
// Bottom and top of the tongue (the fork jaws are below and above)
joint_tongue_z = [7, 25];
// Gap between mating faces of the two halves
joint_gap = 0.2;
// Extra gap along the split line in the first layers on the bed (elephant's foot relief)
joint_front_relief = 0.3;
// Distance of the two joint screws from the front face and from the rear end of the joint block
joint_bolt_inset = 9;
// Screw diameter (4 = M4)
joint_screw_d = 4;
// Screw length
joint_screw_len = 30;
// Height of the screw head (4 = socket cap, 2.2 = button head)
joint_head_h = 4;
// Washer thickness under the head (0 = no washer)
joint_washer_t = 0.8;
// Counterbore diameter (10 fits an M4 washer)
joint_cbore_d = 10;
// Nut size across flats (7 = M4)
joint_nut_af = 7;
// Nut thickness (3.2 = M4)
joint_nut_h = 3.2;
// Added to the nut pocket across flats (0.1 = press fit)
joint_nut_fit = 0.1;

/* [Fan] */
fan_enable = true;
// Frame size (80 = 80 mm fan)
fan_size = 80;
// Frame thickness
fan_t = 25;
// Distance between mounting holes
fan_hole_pitch = 71.5;
// Diameter of the screw holes in the hanger (4.5 = M4 or self-tapping fan screws)
fan_screw_d = 4.5;
// Opening for the airflow
fan_bore = 77;
// Upward tilt of the airflow in degrees
fan_tilt = 10;
// Thickness of the hanger rail and of the roof it hangs from
fan_rail_t = 4;
fan_roof_t = 3;
// How far the hanger rail reaches down the fan frame
fan_rail_h = 12;
// Gap between the fan and the roof above it
fan_roof_gap = 0.5;
// Gap between the fan outlet and the left cage wall
fan_wall_gap = 1;
// Gap between the torsion box and the front edge of the fan
fan_front_gap = 1;

/* [Printer] */
// Longest part allowed on the bed
max_part_len = 250;

/* [Hidden] */
$fn = 48;
eps = 0.01;
big = 1000;
H = panel_h;
t = wall_t;
xlim = rack_opening / 2 - side_clearance;

// ---- cage interiors ---------------------------------------------------------
lw = left_dev[0] + tolerance;
lh = left_dev[1] + tolerance;
ld = left_dev[2] + tolerance;
rw = right_dev[0] + tolerance;
rh = right_dev[1] + tolerance;
rd = right_dev[2] + tolerance;

stop_t = back_stop != "none" ? back_stop_t : 0;
l_depth = front_recess + ld + stop_t;   // length of the left cage from the front face
r_depth = front_recess + rd + stop_t;

// ---- X layout ---------------------------------------------------------------
xj0 = joint_x - joint_w / 2 - t;        // right inner face of the left cage
xj1 = joint_x + joint_w / 2 + t;        // left inner face of the right cage
x_tongue_tip = xj0 + t;
x_jaw_tip = xj1 - t;
lx0 = xj0 - lw;
lx1 = xj0;
rx0 = xj1;
rx1 = xj1 + rw;
left_bay = lx0 - t + xlim;              // free width left of the left cage
right_bay = xlim - (rx1 + t);           // free width right of the right cage
left_part_len = panel_w / 2 + x_jaw_tip - joint_gap / 2;
right_part_len = panel_w / 2 - x_tongue_tip - joint_gap / 2;

// ---- Z layout ---------------------------------------------------------------
function cage_z0(h) = cage_valign == "bottom" ? t : (H - h) / 2;
lz0 = cage_z0(lh);
lz1 = lz0 + lh;
rz0 = cage_z0(rh);
rz1 = rz0 + rh;

// ---- joint ------------------------------------------------------------------
joint_bolt_y = [joint_bolt_inset, joint_depth - joint_bolt_inset];
nut_pocket = joint_nut_h + 0.3;
// seat of the screw head (or washer): the screw tip ends 0.3 mm inside the bottom face
joint_seat_z = joint_screw_len + 0.3 - joint_washer_t;

// ---- fan (2D, in the X-Z plane) ---------------------------------------------
fan_a = [cos(fan_tilt), sin(fan_tilt)];     // direction of the airflow
fan_u = [-sin(fan_tilt), cos(fan_tilt)];    // "up" along the fan frame
fan_Pz = H - fan_roof_t - fan_roof_gap;     // top edge of the outlet face = highest point of the fan
fan_Px = lx0 - t - fan_wall_gap
         - max(0, (fan_Pz - max(0, fan_Pz - fan_size * cos(fan_tilt))) * tan(fan_tilt));
fan_P = [fan_Px, fan_Pz];
fan_Q = fan_P - fan_t * fan_a;              // top edge of the inlet face
fan_C = fan_P - fan_t / 2 * fan_a - fan_size / 2 * fan_u;   // centre of the fan
fan_y0 = ear_box_depth + fan_front_gap;     // front edge of the fan
fan_y1 = fan_y0 + fan_size;
fan_mount_y1 = fan_y1 + 1;
fan_bottom_z = min(fan_Q[1] - fan_size * fan_u[1], fan_P[1] - fan_size * fan_u[1]);
fan_rail_up = (H - fan_Q[1]) / fan_u[1];
fan_rail_pts = [
    fan_Q + fan_rail_up * fan_u,
    fan_Q - fan_rail_h * fan_u,
    fan_Q - fan_rail_h * fan_u - fan_rail_t * fan_a,
    fan_Q + fan_rail_up * fan_u - fan_rail_t * fan_a,
];
fan_rail_min_x = min([for (p = fan_rail_pts) p[0]]);

// ---- report and sanity checks -------------------------------------------------
echo(str("Left cage inside  : ", lw, " x ", lh, " x ", front_recess + ld, " mm"));
echo(str("Right cage inside : ", rw, " x ", rh, " x ", front_recess + rd, " mm"));
echo(str("Free bay left / right of the cages : ", left_bay, " / ", right_bay, " mm"));
echo(str("Printed length left / right half   : ", left_part_len, " / ", right_part_len, " mm"));
echo(str("Printed height left / right half   : ",
         fan_enable ? max(l_depth, fan_mount_y1) : l_depth, " / ", r_depth, " mm"));
if (fan_enable) {
    echo(str("Fan: top ", H - fan_Pz, " mm below the panel top, bottom ", -fan_bottom_z,
             " mm below the panel bottom, front edge ", fan_y0, " mm behind the front face"));
    echo(str("Fan hanger: ", fan_rail_min_x + xlim, " mm from the left clearance line"));
}

assert(lh + 2 * t <= H && rh + 2 * t <= H, "A device is too tall for a 1U panel");
assert(left_bay >= 0 && right_bay >= 0, "Devices + joint do not fit between the rack rails");
assert(left_part_len <= max_part_len,
       str("Left half is ", left_part_len, " mm long - move joint_x to the left"));
assert(right_part_len <= max_part_len,
       str("Right half is ", right_part_len, " mm long - move joint_x to the right"));
assert(back_stop == "strap" || back_stop == "corners" || back_stop == "none", "Unknown back_stop");
assert(!(front_lip > 0 && back_stop != "none"),
       "front_lip and back_stop are both set: the device could not be inserted");
assert(H - joint_seat_z >= joint_head_h + joint_washer_t,
       "Joint screw is too long: its head would stick out of the top");
assert(joint_seat_z - joint_tongue_z[1] >= 3,
       "Joint screw is too short for this tongue: lower joint_tongue_z[1]");
assert(joint_tongue_z[0] >= nut_pocket + 2.5, "joint_tongue_z[0] leaves too little under the nut");
assert(joint_w >= joint_cbore_d + 3, "joint_w is too narrow for the counterbore");
assert(joint_depth <= min(l_depth, r_depth), "joint_depth is deeper than a cage");
assert(joint_bolt_inset >= joint_cbore_d / 2 + 3 && joint_depth - 2 * joint_bolt_inset >= joint_cbore_d + 3,
       "joint_depth / joint_bolt_inset leave too little material around the joint screws");
assert(2 * (ear_box_depth - panel_t) < H, "ear_box_depth is too large");
assert(!fan_enable || (fan_tilt >= 0 && fan_tilt <= 30), "fan_tilt must be between 0 and 30 degrees");
assert(!fan_enable || fan_rail_min_x >= -xlim,
       "Fan does not fit beside the left cage: increase joint_x or reduce fan_tilt / fan_t");

// ============================================================================
//  helpers
// ============================================================================

// extrude a 2D shape drawn in (x, z) along Y from y0 to y1
module extrude_y(y0, y1) {
    translate([0, y1, 0]) rotate([90, 0, 0])
        linear_extrude(height = y1 - y0, convexity = 10) children();
}

// extrude a 2D shape drawn in (y, z) along X from x0 to x1
module extrude_x(x0, x1) {
    translate([x0, 0, 0]) rotate([90, 0, 90])
        linear_extrude(height = x1 - x0, convexity = 10) children();
}

module rounded_rect(w, h, r) {
    if (r > 0) translate([r, r]) offset(r = r) square([w - 2 * r, h - 2 * r]);
    else square([w, h]);
}

// Hexagons filling a w x h rectangle (lower left corner at the origin).
// up = "x" or "y": the local axis that points up on the printer. The hexagons
// get a flat side there, so each one closes with a short bridge.
module hex_grid_2d(w, h, up) {
    if (up == "y") mirror([1, -1, 0]) hex_grid_flat_x(h, w);
    else hex_grid_flat_x(w, h);
}

// hexagons with flats facing +/-X and points facing +/-Y
module hex_grid_flat_x(w, h) {
    px = hex_d + hex_web;
    py = px * sqrt(3) / 2;
    hex_p = hex_d * 2 / sqrt(3);
    if (w >= hex_d && h >= hex_p) {
        nx = floor((w - hex_d) / px) + 1;
        ny = floor((h - hex_p) / py) + 1;
        ox = (w - (nx - 1) * px) / 2;
        oy = (h - (ny - 1) * py) / 2;
        for (j = [0 : ny - 1]) {
            odd = j % 2;
            n = odd ? nx - 1 : nx;
            if (n > 0) for (i = [0 : n - 1])
                translate([ox + (i + odd / 2) * px, oy + j * py])
                    rotate(90) circle(d = hex_p, $fn = 6);
        }
    }
}

// ============================================================================
//  front panel
// ============================================================================

module panel_2d() {
    difference() {
        translate([-panel_w / 2, 0]) rounded_rect(panel_w, H, panel_corner_r);
        translate([lx0 + front_lip, lz0 + front_lip])
            square([lw - 2 * front_lip, lh - 2 * front_lip]);
        translate([rx0 + front_lip, rz0 + front_lip])
            square([rw - 2 * front_lip, rh - 2 * front_lip]);
        for (sx = [-1, 1], dz = ear_holes == "all" ? [-1, 0, 1] : [-1, 1])
            translate([sx * rack_hole_pitch / 2, H / 2 + dz * 15.875]) hull()
                for (dx = [-1, 1])
                    translate([dx * (rack_slot_l - rack_slot_d) / 2, 0]) circle(d = rack_slot_d);
    }
}

module opening_chamfer(x0, z0, w, h) {
    c = opening_chamfer;
    if (c > 0) hull() {
        extrude_y(-eps, 0) translate([x0 - c, z0 - c]) square([w + 2 * c, h + 2 * c]);
        extrude_y(c - eps, c) translate([x0, z0]) square([w, h]);
    }
}

// extrude a 2D shape cut along the split line, with relief in the first layers
module extrude_split(side, y1) {
    relief_h = 0.4;
    extrude_y(0, relief_h + eps) intersection() {
        children();
        split_mask_2d(side, joint_front_relief);
    }
    extrude_y(relief_h, y1) intersection() {
        children();
        split_mask_2d(side);
    }
}

// side: -1 = left half, +1 = right half
module panel(side) {
    difference() {
        extrude_split(side, panel_t) panel_2d();
        if (side < 0)
            opening_chamfer(lx0 + front_lip, lz0 + front_lip, lw - 2 * front_lip, lh - 2 * front_lip);
        else
            opening_chamfer(rx0 + front_lip, rz0 + front_lip, rw - 2 * front_lip, rh - 2 * front_lip);
    }
}

// ============================================================================
//  cages
// ============================================================================

// x0..x1, z0..z1: inside of the cage; depth: length from the front face
// cover_left / cover_right: depth up to which that side wall is covered from the
// outside (torsion box or joint block); its perforation starts behind that
module cage(x0, x1, z0, z1, depth, cover_left, cover_right) {
    hy0 = panel_t + hex_margin;
    hy = depth - stop_t - hex_margin - hy0;
    // floor and ceiling
    for (z = [z0 - t, z1]) translate([0, 0, z])
        linear_extrude(height = t, convexity = 10) difference() {
            translate([x0 - t, panel_t - eps]) square([x1 - x0 + 2 * t, depth - panel_t + eps]);
            if (hex_enable) translate([x0 + hex_margin, hy0])
                hex_grid_2d(x1 - x0 - 2 * hex_margin, hy, "y");
        }
    // side walls, as tall as the panel
    for (s = [0, 1]) extrude_x(s ? x1 : x0 - t, s ? x1 + t : x0) difference() {
        translate([panel_t - eps, 0]) square([depth - panel_t + eps, H]);
        sy0 = (s ? cover_right : cover_left) + hex_margin;
        if (hex_enable) translate([sy0, z0 + hex_side_margin])
            hex_grid_2d(depth - stop_t - hex_margin - sy0, z1 - z0 - 2 * hex_side_margin, "x");
    }
    // stop at the rear
    if (back_stop == "strap") extrude_y(depth - stop_t, depth)
        translate([(x0 + x1 - back_stop_w) / 2, z0 - eps]) square([back_stop_w, z1 - z0 + 2 * eps]);
    if (back_stop == "corners") extrude_y(depth - stop_t, depth)
        for (c = [[x0, z0, 1, 1], [x1, z0, -1, 1], [x0, z1, 1, -1], [x1, z1, -1, -1]])
            polygon([[c[0], c[1]], [c[0] + c[2] * back_stop_corner, c[1]],
                     [c[0], c[1] + c[3] * back_stop_corner]]);
}

// ============================================================================
//  torsion boxes between the rack ears and the cages
// ============================================================================

module ear_box_outline_2d() {       // drawn in (y, z)
    c = ear_box_depth - panel_t;
    polygon([[0, 0], [panel_t, 0], [ear_box_depth, c], [ear_box_depth, H - c], [panel_t, H], [0, H]]);
}

// closed, hollow box from xa to xb with an end cap at the outer end
module ear_box(xa, xb, outer) {     // outer: -1 = cap at xa, +1 = cap at xb
    if (xb - xa > 0.5) {
        extrude_x(xa, xb) difference() {
            ear_box_outline_2d();
            if (xb - xa > 2 * t) offset(delta = -t) ear_box_outline_2d();
        }
        if (xb - xa > 2 * t)
            extrude_x(outer < 0 ? xa : xb - t, outer < 0 ? xa + t : xb) ear_box_outline_2d();
    }
}

// ============================================================================
//  centre joint
// ============================================================================

// Half plane left (side < 0) or right (side > 0) of the split line, in (x, z).
// The tongue belongs to the right half, the fork around it to the left half.
module split_mask_2d(side, relief = 0) {
    z0 = joint_tongue_z[0];
    z1 = joint_tongue_z[1];
    far = side < 0 ? -big : big;
    offset(delta = -joint_gap / 2 - relief) polygon([
        [far, -big], [x_jaw_tip, -big], [x_jaw_tip, z0], [x_tongue_tip, z0],
        [x_tongue_tip, z1], [x_jaw_tip, z1], [x_jaw_tip, big], [far, big]]);
}

module joint_bolt_cuts() {
    for (y = joint_bolt_y) translate([joint_x, y, 0]) {
        translate([0, 0, -1]) cylinder(d = joint_screw_d + 0.5, h = H + 2);
        translate([0, 0, joint_seat_z]) cylinder(d = joint_cbore_d, h = H);
        // nut pocket, a flat of the hexagon facing up on the printer
        translate([0, 0, -1])
            cylinder(d = (joint_nut_af + joint_nut_fit) / cos(30), h = nut_pocket + 1, $fn = 6);
    }
}

module joint_block(side) {
    difference() {
        extrude_split(side, joint_depth) translate([xj0, 0]) square([xj1 - xj0, H]);
        joint_bolt_cuts();
    }
}

// ============================================================================
//  fan
// ============================================================================

// local frame of the fan: origin at its centre, X = airflow, Z = up along the frame
module fan_frame() {
    translate([fan_C[0], (fan_y0 + fan_y1) / 2, fan_C[1]]) rotate([0, -fan_tilt, 0]) children();
}

module fan_mount() {
    // roof over the fan bay
    translate([-xlim, 0, H - fan_roof_t]) cube([lx0 - t + eps + xlim, fan_mount_y1, fan_roof_t]);
    // hanger rail on the inlet side of the fan, hanging from the roof
    difference() {
        extrude_y(panel_t - eps, fan_mount_y1) intersection() {
            polygon(fan_rail_pts);
            translate([-big, 0]) square([2 * big, H]);
        }
        fan_frame() {
            rotate([0, 90, 0]) cylinder(d = fan_bore, h = 4 * fan_t, center = true, $fn = 96);
            for (sy = [-1, 1]) translate([0, sy * fan_hole_pitch / 2, fan_hole_pitch / 2])
                rotate([0, 90, 0]) cylinder(d = fan_screw_d, h = 4 * fan_t, center = true);
        }
    }
}

// simple stand-in for the fan (preview and clearance checks)
module fan_ghost(shrink = 0) {
    fan_frame() difference() {
        cube([fan_t - shrink, fan_size - shrink, fan_size - shrink], center = true);
        rotate([0, 90, 0]) cylinder(d = fan_bore - 1, h = fan_t + 1, center = true);
        for (sy = [-1, 1], sz = [-1, 1]) translate([0, sy * fan_hole_pitch / 2, sz * fan_hole_pitch / 2])
            rotate([0, 90, 0]) cylinder(d = 4.3, h = fan_t + 1, center = true);
    }
    fan_frame() rotate([0, 90, 0]) cylinder(d = 36, h = fan_t - 4, center = true);
}

// ============================================================================
//  the two halves
// ============================================================================

module left_half() {
    panel(-1);
    cage(lx0, lx1, lz0, lz1, l_depth, ear_box_depth, joint_depth);
    ear_box(-xlim, lx0 - t + eps, -1);
    joint_block(-1);
    if (fan_enable) fan_mount();
}

module right_half() {
    panel(1);
    cage(rx0, rx1, rz0, rz1, r_depth, joint_depth, ear_box_depth);
    ear_box(rx1 + t - eps, xlim, 1);
    joint_block(1);
}

module devices_ghost(shrink = 0) {
    // measured sizes are [width, height, depth] = [X, Z, Y]
    translate([(lx0 + lx1 - left_dev[0]) / 2 + shrink / 2, front_recess + shrink / 2, lz0 + shrink / 2])
        cube([left_dev[0] - shrink, left_dev[2] - shrink, left_dev[1] - shrink]);
    translate([(rx0 + rx1 - right_dev[0]) / 2 + shrink / 2, front_recess + shrink / 2, rz0 + shrink / 2])
        cube([right_dev[0] - shrink, right_dev[2] - shrink, right_dev[1] - shrink]);
}

// front face down on the bed, cages pointing up
module as_printed() {
    rotate([90, 0, 0]) children();
}

// ============================================================================
//  output
// ============================================================================

if (part == "left") {
    if (print_orientation) translate([(panel_w / 2 - x_jaw_tip) / 2, H / 2, 0]) as_printed() left_half();
    else left_half();
} else if (part == "right") {
    if (print_orientation) translate([-(panel_w / 2 + x_tongue_tip) / 2, H / 2, 0]) as_printed() right_half();
    else right_half();
} else if (part == "plate") {
    translate([(panel_w / 2 - x_jaw_tip) / 2, H + 5, 0]) as_printed() left_half();
    translate([-(panel_w / 2 + x_tongue_tip) / 2, -5, 0]) as_printed() right_half();
} else if (part == "assembly") {
    color("SteelBlue") translate([-explode / 2, 0, 0]) left_half();
    color("DarkOrange") translate([explode / 2, 0, 0]) right_half();
    if (show_devices) color("Silver", 0.5) devices_ghost();
    if (show_fan && fan_enable) color("DimGray", 0.7) translate([-explode / 2, 0, 0]) fan_ghost();
}
