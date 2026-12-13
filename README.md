# 19" 1U rack mount for two devices without rack ears

Parametric OpenSCAD design: two hex-ventilated cages side by side behind a 1U front
panel, printed as two halves that bolt together in the middle, with a hanger for an
80 mm fan on the left.

![front left](images/view_front_left.png)
![rear left](images/view_rear_left.png)

| | |
|---|---|
| ![fan bay](images/view_fan_bay.png) | ![joint](images/view_joint.png) |

## Files

| File | |
|---|---|
| `rack_mount.scad` | the design; all dimensions are parameters (Customizer-friendly) |
| `stl/rack_mount_left.stl`, `stl/rack_mount_right.stl` | both halves with the default parameters, oriented as printed |
| `build.sh` | re-exports the STLs, e.g. `./build.sh -D tolerance=1.5` |
| `render_views.sh` | re-renders the pictures in `images/` |
| `tests/run_checks.sh` | checks that the halves are valid solids and that nothing collides |

## What it is

* **Cages** – inside size = measured device size + `tolerance` (default 1 mm on width,
  height *and* depth, i.e. 0.5 mm per side). Walls are 3 mm. Floor, ceiling and both
  side walls of both cages are perforated. The device slides in from the front, ends
  flush with the panel and is stopped by small corner tabs at the rear
  (`back_stop = "strap"` gives the 20 mm centre strap of the Onshape design instead).
* **Centre joint** – a tongue on the right half sits in a fork on the left half and is
  clamped by two vertical M4 screws with press-fit nuts. The joint block is only 36 mm
  deep (`joint_depth`); behind it the two inner cage walls are perforated and the 14 mm
  gap between the cages is open to the top, bottom and rear, so air leaving the side of
  one device can cross to the other or escape.
* **Against sagging** – the weak spots of a flat panel are the plain strips between the
  rack ears and the cages (they twist) and the joint (it hinges). Here the strips are
  closed, hollow torsion boxes, and the joint is clamped so it has no play.
* **Fan** – hangs from a rail under a roof in the bay left of the left cage, blowing to
  the right and `fan_tilt` (10°) upwards. Its top is 3.5 mm below the top of the mount;
  it reaches 43 mm below the bottom of the panel.

## Things to check before printing

* The fan occupies the space **below** the mount on the left: about 27–66 mm from the
  left end of the panel, 19–99 mm behind the front face, 43 mm down. That part of the
  rack unit below has to be free. It also needs some air on its left side.
* The fan is held by its **top two holes only**, with screws from the left (inlet) side.
  That side is not reachable once the mount is in the rack, so fit the fan first.
* Devices go in from the front and are not locked against being pulled out forwards.
  If that matters, thread a cable tie through the hex holes behind the device, or set
  `front_lip = 2` and `back_stop = "none"` to get a bezel instead (device goes in from the rear).
* The torsion boxes cover the first 18 mm of the outer side walls and the joint block
  the first 36 mm of the inner ones; the side perforation starts behind them.
* Rack holes are slots for M6 (`rack_slot_d`), three per ear.

## Printing (Bambu Lab P1S)

* PETG, front face down, **no supports**. Every wall is vertical in that orientation,
  the hexagons close with a 4.6 mm bridge, the largest bridges are the rear corner
  tabs and the 11 mm lids of the torsion boxes.
* The halves are 249.7 and 246.7 mm long. They fit the 256 mm bed straight, but not
  with a brim; turn the part diagonally on the plate if you want one.
* Stiffness comes from the walls: 4 wall loops (3 mm walls become solid), 20 % infill
  for the joint block.
* If parts come out tight, raise `tolerance` (devices) or `joint_gap` (joint) rather
  than scaling the model.

## Hardware

| Qty | Part | Where |
|---|---|---|
| 2 | M4 x 30 socket head cap screw | joint (M4 x 35 also fits: set `joint_screw_len = 35`) |
| 2 | M4 washer, 2 M4 hex nut | joint |
| 2 | fan screw, or M4 x 12 + nut | fan to hanger |
| 1 | 80 x 80 x 25 mm fan | |
| 4–6 | rack screws with washers | |

## Assembly

1. Press the two M4 nuts into the hexagonal pockets on the underside of the left half.
2. Push the tongue of the right half into the fork, front faces flush on a flat surface.
3. Insert the two M4 screws with washers from the top and tighten them firmly; this
   pulls the fork onto the tongue and takes the play out of the joint.
4. Screw the fan to the hanger rail through its top two holes, airflow arrow pointing
   towards the cages.
5. Mount in the rack, then slide the devices in from the front.

## Parameters you are most likely to change

| Parameter | Default | |
|---|---|---|
| `left_dev`, `right_dev` | measured sizes | `[width, height, depth]` |
| `tolerance` | 1.0 | added to every measured dimension |
| `joint_x` | 1.5 | shifts everything sideways: more room for the fan against a longer left half |
| `joint_depth` | 36 | deeper = stiffer joint, less side ventilation on the inner walls |
| `fan_tilt` | 10 | up to about 14° fits; 15° needs `joint_x = 2` and `max_part_len = 251` |
| `fan_enable` | true | false leaves only a torsion box on the left |
| `hex_d`, `hex_web` | 8, 3 | hexagon size and web |
| `cage_valign` | center | or `bottom` |
| `panel_t` | 3 | front panel thickness; 5 gives sturdier ears for about 15 g more filament |

OpenSCAD prints the resulting layout (free space, part lengths, fan position) to the
console and stops with a message if something does not fit.
