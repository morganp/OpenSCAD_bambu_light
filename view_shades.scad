// The five shades, each fitted to a head (shown mouth up so the shade is easy to see).
include <mecha_lamp.scad>
part = "none_";
names = ["lens", "gem", "cone", "lantern", "louvre"];
for (i = [0:4]) translate([(i - 2) * 135, 0, 0]) {
    color("dimgray") head();
    color("white") translate([0, 0, HEAD_H + 1 + shade_h(names[i])]) mirror([0, 0, 1]) shade_part(names[i]);
    color("black") translate([0, -80, 0]) linear_extrude(1) text(names[i], size = 16, halign = "center");
}
