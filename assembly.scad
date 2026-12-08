// Nusfjord Big Box insert: full assembly from the real part models, placed
// as in layout.scad, with the board stack and rulebook on top.
//
//   view = "exploded" | "assembled" | "section" | "trays" | "boards" |
//          "boards_exploded"
//   "boards" shows every board below the player boards, each on its own and
//   labeled, lying on the trays. "boards_exploded" spreads them apart layer
//   by layer, without the trays.
//   "assembled" is a cutaway: front and left box walls removed, boards
//   see-through. "section" slices across the box width. "trays" shows only
//   the trays, in place.

use <deck_tray.scad>
use <supply_tray.scad>
use <player_kit.scad>
use <guest_tray.scad>
use <tiles.scad>
use <layout.scad>
use <scad-insert-lib/nest.scad>

view    = "exploded";
explode = 40;

// ---------- box and placement ----------
box     = [307, 217, 69];
gap     = 0.5;
deck_l  = deck_dims()[0];

// part sizes, read from the part models, so they cannot go stale
kit_size  = kit_dims()[0];
nest      = nest_sink();           // how far a nested piece sinks in (scad-insert-lib/nest.scad)
kit_h     = kit_dims()[2];         // kits and guest tray
guest     = guest_dims();
forest    = forest_dims();         // one of two, as modeled: stack along x
turn_bits = turn_bits_dims();
ship      = ship_dims();           // as modeled: rows along x
supply    = supply_dims();         // lip column trays
assert(guest[2] == kit_h, "the guest trays and the kits must be the same height");
med       = [179, 210];            // medium board stack outline (A building)

// along the box: deck tray, lip column (supply trays), then the medium
// board stack against the far wall, with the trays under it
x_lip   = gap + deck_l + gap;
x_med   = box[0] - gap - med[0];   // near edge of the medium board stack
x_under = x_med;                   // trays under the stack start here
y_grid  = gap + forest[0] + gap;   // kit grid, beside the forest tray
x_strip = x_under + 2 * kit_size + gap;   // strip along the far wall

// ---------- fit checks ----------
echo(str("Lip column: ", supply[0], " mm in ", x_med - x_lip, " mm"));
echo(str("Under the stack, along the box: forest ", forest[1], ", kit grid ",
         2 * kit_size + gap, ", then the ship strip ", ship[1], " in ",
         box[0] - gap - x_strip - gap, " mm"));
y_forest2 = y_grid + kit_size + gap + turn_bits[1] + gap;
echo(str("Under the stack, across the box: ", y_forest2 + forest[0],
         " of ", box[1], " mm"));
echo(str("Ship strip across the box: ship ", ship[0], ", guest trays ", guest[1], " in ",
         box[1] - gap - ship[0] - gap - gap, " mm; along the box ", guest[0], " in ",
         box[0] - gap - x_strip - gap, " mm"));
echo(str("Nested stacks: kits ", 2 * kit_h - nest, ", supply ", 2 * supply[2] - nest, " mm"));

// ---------- layers ----------
function lift(i) = view == "exploded" ? i * explode : 0;

module trays() {
    // deck tray, with its label inlay
    translate([gap, gap, 0]) {
        color("burlywood") deck_tray_part();
        color("white") deck_labels_part();
    }
    // lip column: the two supply trays, nested
    for (j = [0 : 1])
        color(j == 0 ? "lightsteelblue" : "lightblue")
            translate([x_lip, gap, j * (supply[2] - nest + lift(0.5))])
                supply_tray_part();
    // under the stack: two forest trays, turned so the tiles run along the
    // box, one on each side of the kit grid
    for (y = [gap, y_forest2])
        color("darkolivegreen") translate([x_under + forest[1], y, 0]) rotate(90) forest_tray();
    // kit grid: 2 x 2 cells. Two stacks of 2 kits, a kit with the spare
    // bits tray, and the turn order tray
    kit_colors = ["firebrick", "royalblue", "seagreen", "goldenrod", "mediumpurple"];
    cells = [[0, 0], [1, 0], [0, 1]];
    for (c = [0 : 2]) {
        pos = [x_under + cells[c][0] * (kit_size + gap), y_grid + cells[c][1] * (kit_size + gap)];
        color(kit_colors[2 * c]) translate([pos[0], pos[1], 0]) kit_part();
        translate([pos[0], pos[1], kit_h - nest + lift(0.5)])
            if (c < 2) color(kit_colors[2 * c + 1]) kit_part();
            else color("tan") bits_part();
    }
    color("cadetblue")
        translate([x_under + kit_size + gap, y_grid + kit_size + gap, 0]) turn_bits_tray();
    // strip along the far wall: the ship tray, turned, then the two guest
    // trays, nested
    color("slategray") translate([x_strip + gap + ship[1], gap, 0]) rotate(90) ship_tray();
    for (j = [0 : 1])
        color(j == 0 ? "darkkhaki" : "khaki")
            translate([x_strip + gap, gap + ship[0] + gap, j * (kit_h - nest + lift(0.5))])
                guest_tray_part();
}

module boards() {
    translate([0, 0, lift(1)]) board_layout();
    translate([0, 0, lift(2.2)]) player_boards();
    translate([0, 0, lift(2.8)]) rulebook();
}

// ---------- individual boards (sizes from MEASUREMENTS.md) ----------
board_t  = 2.1;                    // per board, in a stack
show_layers = [0, 5];              // first and last board layer to draw
base_z   = 43.9;                   // top of the supply-zone trays

// one board, with its name on top
module board(name, size, pos, layer, col) {
  if (layer >= show_layers[0] && layer <= show_layers[1]) {
    z = base_z + layer * board_t + (view == "boards_exploded" ? layer * 30 : 0);
    translate([pos[0], pos[1], z]) {
        // drawn 0.6 mm small on each side, so neighboring boards show apart
        color(col) translate([0.6, 0.6, 0]) cube([size[0] - 1.2, size[1] - 1.2, board_t]);
        // label at the front-left corner, which stays visible between
        // stacked boards and in the exploded view; narrow boards are
        // labeled up their left edge
        narrow = size[1] > size[0] * 1.6;
        ts = min(6, (narrow ? size[0] : size[1]) / 4);
        color("black") translate([0, 0, board_t])
            linear_extrude(0.3)
                if (narrow)
                    translate([3 + ts, 4]) rotate(90)
                        text(name, size = ts, halign = "left", valign = "bottom",
                             font = "Liberation Sans:style=Bold");
                else
                    translate([4, 4])
                        text(name, size = ts, halign = "left", valign = "bottom",
                             font = "Liberation Sans:style=Bold");
    }
  }
}

module board_layout() {
    // layers 0-3: the medium boards. Each lies with its 179 mm side along
    // the box, inside the A building outline, against the far wall. The
    // supply trays in the lip column hold the near edge.
    xm = x_med;
    ya = (box[1] - med[1]) / 2;
    board("A building", [179, 210], [xm, ya], 0, "sienna");
    board("Action", [179, 164], [xm, (box[1] - 164) / 2], 1, "peru");
    board("Elder", [179, 164], [xm, (box[1] - 164) / 2], 2, "burlywood");
    board("B building", [179, 139], [xm, ya], 3, "tan");
    board("Imitation", [166, 21], [xm + (179 - 166) / 2, ya + med[1] - 21], 3, "orange");
    // layers 4-5: the five player elder boards run along the box, as long
    // as the player boards, in rows of 2, 2 and 1 across the box width.
    // They rest on the deck tray and on the medium boards.
    el = 291;
    x_el = (box[0] - el) / 2;
    y_el = (box[1] - 3 * 71) / 2;
    for (r = [0 : 2], k = [0 : 1])
        if (r < 2 || k == 0)
            board(str("Player elder ", 2 * r + k + 1), [el, 71],
                  [x_el, y_el + r * 71], 4 + k,
                  r % 2 == 0 ? "saddlebrown" : "chocolate");
    // layer 5: banquet board on the single row
    board("Banquet", [289, 40], [(box[0] - 289) / 2, y_el + 142 + (71 - 40) / 2], 5, "gold");
}

// ---------- output ----------
if (view == "trays") trays();
else if (view == "boards") {
    color("gray", 0.35) trays();
    board_layout();
}
else if (view == "boards_exploded") board_layout();
else if (view == "section") {
    intersection() {
        union() { trays(); boards(); }
        translate([-5, box[1] / 2 + 5, -5]) cube([box[0] + 10, 1, box[2] + 20]);
    }
}
else {
    if (view == "assembled") box_outline();
    trays();
    boards();
}
