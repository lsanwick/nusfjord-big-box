// Raised icons for tray floors. Use with:  use <icons/emboss.scad>
//
// emboss(name, size, axis, h) makes a raised icon, centered on the origin,
// standing on z = 0:
//   name  "wood", "fish", "guest", "coin_5" or "coin_1" (icons/<name>.svg)
//   size  icon size in mm along `axis`
//   axis  "w" sizes the width, "h" sizes the height
//   h     relief height (0.6 mm = three 0.2 mm layers)
// The top edge steps in by `step`, so pieces slide over the icon when you
// scoop instead of catching on a square edge.

icon_dir = "";   // icons are next to this file

module icon_2d(name, size, axis = "w") {
    resize(axis == "w" ? [size, 0] : [0, size], auto = true)
        import(str(icon_dir, name, ".svg"), center = true);
}

module emboss(name, size, axis = "w", h = 0.6, step = 0.3) {
    linear_extrude(h / 2) icon_2d(name, size, axis);
    translate([0, 0, h / 2 - 0.01])
        // offset(r) rounds the inset, so thin parts of an icon cannot pinch
        // to a single point (that leaves non-manifold edges)
        linear_extrude(h / 2 + 0.01) offset(r = -step) icon_2d(name, size, axis);
}
