// Wall mount with its two toothed discs fitted. The hex pocket only holds the disc,
// the 36 teeth set the joint positions (10 degree steps).
include <mecha_lamp.scad>
part = "none_";
color("gray") wall_mount();
for (s = [-1, 1]) color("orange")
    translate([0, s * (TONGUE_T/2 - HEX_D + 0.01), WALL_T + WALL_OFF]) rotate([-s * 90, 0, 0]) rotate(30) disc();
// screw covers: three fitted, one lifted to show the thread
for (i = [0:3]) color("orange")
    translate([WALL_SCREWS[i].x, WALL_SCREWS[i].y, WALL_T + CAP_H + (i == 0 ? 14 : 0)]) rotate([180, 0, 0]) screw_cap();
