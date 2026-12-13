#!/bin/sh
# Renders preview images of the assembly into images/ (needs openscad and xvfb-run).
set -e
cd "$(dirname "$0")"
mkdir -p images
shot() { # name, projection (p|o), camera, extra -D options...
    name=$1; proj=$2; cam=$3; shift 3
    xvfb-run -a openscad -o "images/$name.png" --imgsize=1800,1000 --camera="$cam" \
        --projection="$proj" --colorscheme=Tomorrow "$@" rack_mount.scad 2>/dev/null
    echo "images/$name.png"
}
shot view_front_left   p "0,50,0,65,0,330,820"
shot view_rear_left    p "0,50,0,60,0,215,820"
shot view_rear_right   p "0,50,0,60,0,145,820"
shot view_below_left   p "0,50,-10,115,0,325,820"
shot view_front        o "0,0,0,90,0,0,900"
shot view_top          o "0,60,0,0,0,0,900"
shot view_exploded     p "0,50,0,60,0,205,900" -D explode=40 -D show_devices=false
shot view_fan_bay      p "-195,55,0,80,0,250,360" -D show_devices=false
shot view_joint        p "0,50,20,50,0,160,330" -D show_devices=false -D show_fan=false
shot view_plate        p "0,0,40,60,0,20,700" -D 'part="plate"'
