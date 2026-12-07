# Insert helper library

This folder holds OpenSCAD helpers for 3D-printed board game inserts. Every part of the Nusfjord insert uses them. Each helper does one job: a rounded outline, a scooped pocket, a finger dip, a raised icon, a lid pattern or a nesting foot. `scoop_tray()` puts them together into a complete tray in one call.

![Example parts](../preview/lib_example.png)

`example.scad` builds the three parts in the picture. Start there.

## Use the library

Add this line at the top of your model:

```openscad
include <lib/all.scad>
```

The library files hold only modules and functions. The include adds no geometry and sets none of your variables. To load one file only, use `use <lib/cavity.scad>` (for example).

The helpers take their facet count from `$fn`. Set `$fn` in your model, for example `$fn = 48;`.

Every cutter (pocket, dip, engrave) reaches past the surface it cuts, so the cut is clean. Subtract cutters inside `difference()`.

## Files

| File | Helpers | What they make |
|---|---|---|
| `shapes.scad` | `rrect`, `rrect_in`, `rbox` | Rounded rectangles and boxes |
| `cavity.scad` | `pocket`, `scoop` | Pockets, slots and scooped bowls |
| `dips.scad` | `dip_profile`, `finger_dip`, `edge_dip` | Finger dips |
| `relief.scad` | `fit`, `bold`, `raised`, `engrave`, `inlay` | Raised, sunk and inlaid text and icons |
| `lid.scad` | `honeycomb`, `hex_holes`, `snap_ridge`, `flip_for_print` | Patterned lids and snaps |
| `nest.scad` | `nest_body`, `nest_recess`, `nest_sink`, `nest_gap` | Pieces that stack on each other |
| `tray.scad` | `scoop_tray`, `tray_cells` | A complete scooped tray |

## Shapes

`rrect(size, r)` makes a rounded rectangle with its lower left corner at the origin. `r` is one radius, or four radii in the order `[x0y0, x1y0, x0y1, x1y1]`. A radius of 0 gives a sharp corner.

`rrect_in(size, r, i)` makes the same rectangle, moved in by `i` on every side. The corners keep their centers, so the radius drops by `i`.

`rbox(size, r, chamfer)` makes a box with rounded vertical corners. `chamfer` puts a 45 degree bevel on the bottom edge. The bevel takes up elephant's foot, the flare of the first printed layers.

The outlines are hulls of circles, not `offset()`. `offset()` picks its facet count from the radius, so outlines at different insets do not line up. Then two 45 degree faces do not meet cleanly at the corners.

## Cavities

`pocket(size, r, floor_r)` makes a pocket cutter with straight walls. `floor_r` rounds the edge between the walls and the floor. Use 0 for a flat, sharp floor.

`scoop(size, r)` makes a bowl whose corners and floor edges have the same radius `r`. Pieces slide out of it from any side.

Look at the outer corner of radius R next to a pocket corner. Give that pocket corner radius R minus the wall thickness, and the wall stays even around the corner. A square inside corner leaves a thin spot there.

## Finger dips

`finger_dip(center, w, depth, top, from, to, fillet, along)` cuts a U-shaped dip with rounded top edges through a tray. With `along = "y"`, the U lies across x and the cut runs along y from `from` to `to`. With `along = "x"`, the U lies across y.

`edge_dip(half_len, half_w, depth, fillet)` cuts half an ellipsoid with a rounded top edge. It suits a spot where a finger tips up a lid or a disc.

## Reliefs: raised, engraved and inlaid shapes

Each relief helper takes its 2D shape as children. A child can be `text()`, `import("file.svg")` or any 2D shape. Import SVG files from your own model, because `import()` finds a relative path from the file that calls it.

```openscad
raised(0.6) fit(18) import("icons/ship.svg", center = true);
translate([x, y, top]) engrave(0.6) text("5P", size = 4.5, halign = "center", valign = "center");
```

The helpers work like this:

- `raised(h, step)` makes a shape that stands on z = 0. Its top half steps in by `step`, so pieces slide over it.
- `engrave(depth)` makes a cutter for a shape sunk into a surface at z = 0.
- `inlay(depth)` makes the fill for that cut. Export it as a second object, and print it in a second filament.
- `fit(size, axis)` scales a shape to a width (`"w"`) or a height (`"h"`).
- `bold(r)` thickens thin strokes, so a 0.4 mm nozzle prints every line.

## Lids

`honeycomb(area, hex_r, web, frame, keep_out, rows)` returns the centers of a honeycomb of holes. It keeps only whole holes, a solid frame around the edge, and solid rectangles in `keep_out`. `hex_holes(centers, hex_r, h)` cuts the holes.

`snap_ridge(len, r)` makes a short ridge with round ends. If you put ridges on the walls of a lid recess, they stand out past the gap around the lid. Subtract a ridge with radius `r` plus clearance from the lid edge to make its groove.

`flip_for_print(h, y_len)` turns a part over, so its top face lies on the print plate.

## Nesting

`nest_body(size, h, corner_r, rim)` makes the outer body of a piece that stacks on another piece. It has a straight foot with a bevel, then a 45 degree seat. `nest_recess(size, h, corner_r, rim, depth)` cuts the matching pocket and seat into the top of a piece. The upper piece rests on a band of 45 degree slope all the way around, so the slope centers it and it does not rock.

`nest_sink()` gives how far a piece sinks into the piece below. It is 2.55 mm with the default settings. `nest_gap()` gives the gap between the foot and the pocket wall.

## Complete trays

`scoop_tray(size, ...)` makes a box with rounded corners, split into a grid of scooped compartments. `cols` and `rows` give the share of the inside width and length that each compartment gets. With `nest = true`, the tray gets the nesting foot and pocket. Child number k goes on the floor of compartment k, centered.

```openscad
scoop_tray([48, 216, 27.4], rows = [0.35, 0.29, 0.16, 0.20], nest = true) {
    raised(0.6) fit(24) import("icons/fish.svg", center = true);
    raised(0.6) fit(24, "h") import("icons/wood.svg", center = true);
}
```

`tray_cells(size, wall, divider, cols, rows)` gives the compartments as `[x0, y0, width, length]`, so you can place other things in them.

## Check a change

`tools/compare_stl.py old.stl new.stl` measures how much two STL files differ. Run it before and after you change a helper, to make sure that no part changed by accident. `tools/check_manifold.py file.stl` reports edges that a slicer must repair.
