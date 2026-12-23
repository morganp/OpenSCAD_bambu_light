// Honeycomb cone shade, mouth toward you. Left: striped, three filaments.
// Middle: all one translucent colour. Right: side view fitted to the head.
include <mecha_lamp.scad>
part = "none_";
translate([-135, 0, 0]) rotate([180, 0, 0]) shade_part("comb");
rotate([180, 0, 0]) color("orange", 0.7) shade_comb();
translate([135, 0, -COMB_H]) {
    shade_part("comb");
    color("silver") translate([0, 0, COMB_H + HEAD_H + 1]) rotate([180, 0, 0]) head();
}
