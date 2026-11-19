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
use <tiles.scad>
use <layout.scad>

view    = "exploded";
explode = 40;

// ---------- box and placement (from layout.scad) ----------
box     = [307, 217, 69];
gap     = 0.5;
deck_l  = 78;
zone_x0 = deck_l + 2 * gap;        // supply zone starts after the deck tray

// part sizes, from the part models
kit_size  = 71.4;
nest_h    = 22.875;                // kits, guest and supply trays
nest      = 1.85;                  // how far a nested piece sinks in
forest    = [61.4, 142.4, 52.3];
turn_bits = [61.4, 73.1, 52.3];
ship      = [93.7, 34.03, 42.2];
supply    = [93.7, 181.4];

// columns: tiles next to the deck tray, then kits, then supply. The kit and
// supply columns together are as deep as the medium board stack above them.
x_tiles  = zone_x0;
x_kits   = x_tiles + forest[0] + gap;
x_supply = x_kits + kit_size + gap;

// ---------- fit checks ----------
echo(str("Kit column: ", 3 * kit_size + 3 * gap, " of ", box[1], " mm across"));
echo(str("Tile column: ", gap + forest[1] + gap + turn_bits[1], " of ", box[1], " mm"));
echo(str("Supply column: ", gap + ship[1] + gap + supply[1], " of ", box[1], " mm"));
echo(str("Along the box: ", x_supply + ship[0], " of ", box[0], " mm"));
echo(str("Nested stacks: ", 2 * nest_h - nest, " mm tall"));
echo(str("Medium board stack: 165 mm in ", box[0] - gap - x_kits + gap,
         " mm between the tiles column and the far wall"));

// ---------- layers ----------
function lift(i) = view == "exploded" ? i * explode : 0;

module trays() {
    // deck tray, with its label inlay
    translate([gap, gap, 0]) {
        color("burlywood") deck_tray_part();
        color("white") deck_labels_part();
    }
    // kits: stacks of 2, 2, and a kit with the guest tray on top
    kit_colors = ["firebrick", "royalblue", "seagreen", "goldenrod", "mediumpurple"];
    for (s = [0 : 2]) {
        y = gap + s * (kit_size + gap);
        color(kit_colors[2 * s]) translate([x_kits, y, 0]) kit_part();
        translate([x_kits, y, nest_h - nest + lift(0.5)])
            if (s < 2) color(kit_colors[2 * s + 1]) kit_part();
            else color("darkkhaki") guest_part();
    }
    // forest, then turn order and bits
    color("darkolivegreen") translate([x_tiles, gap, 0]) forest_tray();
    color("cadetblue") translate([x_tiles, gap + forest[1] + gap, 0]) turn_bits_tray();
    // ship tray, then the two supply trays, nested
    color("slategray") translate([x_supply, gap, 0]) ship_tray();
    for (j = [0 : 1])
        color(j == 0 ? "lightsteelblue" : "lightblue")
            translate([x_supply, gap + ship[1] + gap, j * (nest_h - nest + lift(0.5))])
                supply_tray_part();
}

module boards() {
    translate([0, 0, lift(1)])   medium_boards();
    translate([0, 0, lift(1.6)]) elder_slab();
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
    // layers 0-3: the medium boards. The A building board lies with its
    // 210 mm edge across the box, and the others stack inside its outline.
    // The stack sits against the far wall, over the kit and supply columns.
    // The raised tiles column holds its near edge.
    xm = box[0] - gap - 165;
    ya = (box[1] - 210) / 2;
    board("A building", [165, 210], [xm, ya], 0, "sienna");
    board("Action", [165, 179], [xm, (box[1] - 179) / 2], 1, "peru");
    board("Elder", [165, 179], [xm, (box[1] - 179) / 2], 2, "burlywood");
    board("B building", [165, 140], [xm, ya], 3, "tan");
    board("Imitation", [166, 21], [xm - 0.5, ya + 210 - 21], 3, "orange");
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
