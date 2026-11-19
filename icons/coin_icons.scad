// Coin icons for the supply trays, exported as 2D SVG.
// A plain disc would not read as a coin, so each icon is a disc with a
// thin ring inside its rim and the numeral cut out, in the deck label font.
//
//   value = "5" | "1"
// Export, then normalize to the traced icons' format (needed for centering):
//   openscad -o icons/coin_5.svg -D 'value="5"' icons/coin_icons.scad
//   python3 tools/normalize_svg.py icons/coin_5.svg

value     = "5";
r         = 50;          // icons are 100 units across
ring_in   = 0.80;        // inner and outer edge of the ring cut, as fractions of r
ring_out  = 0.87;
num_size  = 0.95 * r;
num_font  = "Luminari";

$fn = 128;

difference() {
    circle(r = r);
    difference() {
        circle(r = r * ring_out);
        circle(r = r * ring_in);
    }
    text(value, size = num_size, font = num_font, halign = "center", valign = "center");
}
