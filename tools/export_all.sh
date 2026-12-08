#!/bin/bash
# Export every part of the Nusfjord Big Box insert as binary STL into stl/.
#
#   deck_tray.stl                  deck tray, sleeved cards (print 1)
#   deck_tray_labels.stl           its deck name inlay (load with the tray)
#   deck_lid.stl                   optional honeycomb lid for the deck tray
#   deck_lid_logo.stl              its logo inlay (load with the lid)
#   supply_tray.stl                print 2
#   player_kit.stl                 print 5
#   spare_bits_tray.stl            print 1
#   guest_tray.stl                 print 2
#   forest_tray.stl                print 2
#   turn_order_tray.stl            print 1
#   ship_tray.stl                  print 1
#
# The old lidded deck box (deck_box.scad) is not exported here. Its files
# are in stl/legacy_lidded/.
#
# The models need the scad-insert-lib library in the OpenSCAD library
# folder. To install it, see https://github.com/lsanwick/scad-insert-lib
#
# Run from anywhere:  bash tools/export_all.sh
set -euo pipefail

cd "$(dirname "$0")/.."
OPENSCAD="${OPENSCAD:-/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD}"
mkdir -p stl

export_part() {
    # export_part <output name> <model> [extra OpenSCAD args...]
    local out=$1 model=$2
    shift 2
    echo "== $out"
    "$OPENSCAD" -o "stl/$out" --export-format binstl "$@" "$model" 2>&1 \
        | grep -E 'WARNING|ERROR' || true
}

export_part deck_tray.stl        deck_tray.scad   -D 'part="tray"'
export_part deck_tray_labels.stl deck_tray.scad   -D 'part="labels"'
export_part deck_lid.stl         deck_tray.scad   -D 'part="lid"'
export_part deck_lid_logo.stl    deck_tray.scad   -D 'part="lid_logo"'

export_part supply_tray.stl       supply_tray.scad -D 'part="tray"'
export_part player_kit.stl        player_kit.scad  -D 'part="kit"'
export_part spare_bits_tray.stl   player_kit.scad  -D 'part="bits"'
export_part guest_tray.stl        guest_tray.scad  -D 'part="tray"'
export_part forest_tray.stl       tiles.scad       -D 'part="forest"'
export_part turn_order_tray.stl   tiles.scad       -D 'part="turn_bits"'
export_part ship_tray.stl         tiles.scad       -D 'part="ship"'
