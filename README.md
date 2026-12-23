# Mecha articulated desk and wall lamp

For Bambu Lab LED Lamp Kit 001 (MH001). Version 0.6.0. **Not yet printed.**

![mecha lamp](images/view_iso.png)

## Views

| Side | Front |
|---|---|
| ![side](images/view_side.png) | ![front](images/view_front.png) |
| **Top** | **Rear** |
| ![top](images/view_top.png) | ![rear](images/view_rear.png) |

## Mounts

| Desk stand | Desk clamp |
|---|---|
| ![desk](images/mount_desk.png) | ![clamp](images/mount_clamp.png) |
| **Wall, vertical arm** | **Wall, horizontal arm** |
| ![wall vertical](images/mount_wall_vertical.png) | ![wall horizontal](images/mount_wall_horizontal.png) |

Both wall options use the same `wall_mount`. Its screw pattern is square: tongue pin axis
level = arm moves up and down; turn the plate 90 degrees = arm swings side to side, then fit
one `adapter` before the head so the head still tilts up and down.

## Universal joint standard

Every base and link ends in a **tongue** (male). Every link and the head yoke starts with a
**fork** (female). So parts chain in any order.

| Part | Ends | Use |
|---|---|---|
| `turret`, `wall_mount` | male | start of the chain |
| `link` (160 mm), `link_short` (90 mm) | female, male | arm, extensions |
| `adapter` (56 mm) | female, male turned 90 degrees | swaps vertical and horizontal |
| `yoke` + `head` | female | end of the chain |

Each joint: 4 x `disc`, 1 x `knob`, 1 x M5x40 hex bolt, 1 x M5 nut. Steps of 10 degrees.

## Shades

Print in translucent PETG (safer than PLA near the LED). They push into the head and are held
by four sprung fingers with small bumps. Exit face on the bed, spigot up.

![shades](images/shades.png)

| Shade | Effect | Print note |
|---|---|---|
| `shade_lens` | flat, even diffuser, lowest profile | 100% infill |
| `shade_gem` | faceted dome, wider soft spread | 3 walls |
| `shade_cone` | open task cone, less glare from the side | 3 walls |
| `shade_lantern` | glowing side panels, ambient | 0.8 mm windows |
| `shade_louvre` | honeycomb, anti-glare | print slowly, watch stringing |

## Side panels

Each link takes two glue-in panels (`panel`, or `panel_short`). Flush plate, 0.6 mm raised
lettering, hazard stripes, barcode and screw heads. Print flat and change filament at
z = 1.6, or load `panel` with `panel_marks` as two colours on the AMS.

![link detail](images/link_detail.png)

## Base, head and clamp styling

![base detail](images/base_detail.png)

Slanted slot rows on the base, head and clamp. The base has a colour-block band: change
filament at z = 6. Its front takes a glue-in `badge` (with `badge_marks` for the second colour).

## Honeycomb cone (`comb`)

![comb shade](images/shade_comb.png)

Round mouth, octagon fit at the head, 8 mm honeycomb filter, twisted stripes.

- **One translucent colour:** print `shade_comb`.
- **Multi-material:** load `shade_comb_body`, `shade_comb_stripes` and `shade_comb_filter`
  together as one object in Bambu Studio and give each a filament. Translucent stripes in an
  opaque body glow; an opaque black filter cuts glare best.

## Wall screw covers

![wall mount](images/wall_mount.png)

Each wall screw sits inside a printed M16 x 2 collar. A `screw_cap` (print 4, head face on the
bed) screws over it and hides the screw. Print `cap_test` and one `screw_cap` first to check
the thread fit. Needs `OpenSCAD_threads` and `BOSL2`.

## Measure before printing

No official drawing. Check with calipers, set at the top of `mecha_lamp.scad`:

| Parameter | Default | Source |
|---|---|---|
| `puck_d` | 59.4 | retailer and tool sites |
| `puck_h` | 8 | sources disagree: 8 or 18 |
| `puck_holes` | 28 | one unofficial source |
| `cable_d` | 4 | guess |

## Print list

PETG, 0.4 nozzle, 0.2 layers, no supports. 4 walls on structural parts. `disc` at 0.12 to
0.16 layers. `link` prints standing on its edge (as exported); `adapter` prints on end.

| Build | Parts |
|---|---|
| All | 2 x `link`, 4 x `panel`, `yoke`, `head`, one shade |
| Desk stand | `base`, `base_lid`, `badge`, `turret`, 12 `disc`, 3 `knob` |
| Desk clamp | `clamp`, `clamp_pad`, `turret`, 12 `disc`, 3 `knob` |
| Wall, vertical | `wall_mount`, 4 `screw_cap`, 12 `disc`, 3 `knob` |
| Wall, horizontal | `wall_mount`, 4 `screw_cap`, `adapter`, 16 `disc`, 4 `knob` |

## Other hardware

- Turret: 1 x M5x16 socket head (base) or M5x20 (clamp), washer, M5 nyloc nut
- Head: 2 x M3x8 self-tapping, plus the 2 puck screws from the kit
- Base: 4 x M3x10 self-tapping for the lid, 0.8 kg or more of steel nuts or washers, felt feet
- Clamp: M8x50 hex bolt and nut, desk up to about 39 mm
- Wall: 4 x 4 mm countersunk screws with fixings to suit the wall

## Assembly

1. Glue discs into every hex pocket.
2. Desk or clamp: fit the yaw bolt and washer from below, nyloc in the turret slot, tighten
   until the turret turns stiffly. Base: add ballast, fit the lid.
3. Join the chain with bolts and knobs.
4. Screw the yoke to the head, fit the puck with its cable in the rim slot, push on a shade.
5. Press the cable into the channel along each link, with slack at each joint.

## Limits (checked on the model, sampled poses)

- Joint between two links: bends about 110 degrees each way from straight.
- Level head: clears the arm up to about 38 degrees above horizontal.
- Head tilt after an `adapter`: about -30 to +90 degrees.
- Desk stand tips below about 1.05 kg total (estimate). Do not add links on the desk stand.
  Extensions belong on the clamp or wall, and add load to the first joint.

OpenSCAD view: set `mount` and `shade` in the Customizer.

## Files and dependencies

| Path | What |
|---|---|
| `mecha_lamp.scad` | the whole model; `part` picks one piece, `mount` and `shade` set the assembly view |
| `view_shades.scad`, `view_shade_comb.scad`, `view_wall_mount.scad` | ready made views |
| `stl/` | exported parts |

Needs, in a `libraries` folder two levels up (`../../libraries/`):
`OpenSCAD_scifi` and `OpenSCAD_threads` (local libraries, not published
yet, so the `.scad` files will not build without them; the STLs are ready to print), plus
[BOSL2](https://github.com/BelfrySCAD/BOSL2) on the OpenSCAD library path
(`OpenSCAD_threads` also needs `parametric-knob-maker`).
