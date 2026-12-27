#!/bin/bash

set -euo pipefail

usage() {
    echo "Usage: $0 [color] [output]" >&2
    echo "Example: $0 '#595D60' ../ThreeDToLD/icons/3DToLD_icon.icns" >&2
}

if [[ $# -gt 2 ]]; then
    usage
    exit 2
fi

color="${1:-#595D60}"
output="${2:-}"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_dir="$(cd "$script_dir/.." && pwd)"
icons_dir="$repo_dir/ThreeDToLD/icons"

if [[ -z "$output" ]]; then
    output="$repo_dir/ThreeDToLD/icons/3DToLD_icon.icns"
elif [[ "$output" != /* ]]; then
    output="$PWD/$output"
fi

if ! command -v magick >/dev/null 2>&1; then
    echo "ImageMagick 'magick' is required." >&2
    exit 1
fi

if ! command -v iconutil >/dev/null 2>&1; then
    echo "macOS 'iconutil' is required." >&2
    exit 1
fi

work_dir="$(mktemp -d "${TMPDIR:-/tmp}/3DToLD_icon.XXXXXX")"
iconset="$work_dir/3DToLD.iconset"
mkdir "$iconset"

cleanup() {
    rm -rf "$work_dir"
}
trap cleanup EXIT

find_exact_source() {
    local width="$1"
    local height="$2"
    local png base dimensions

    for png in "$icons_dir"/3DToLD_icon_*.png; do
        [[ -f "$png" ]] || continue
        base="$(basename "$png")"
        if [[ "$base" =~ ^3DToLD_icon_([0-9]+)x([0-9]+)\.png$ ]] &&
           [[ "${BASH_REMATCH[1]}" == "$width" ]] &&
           [[ "${BASH_REMATCH[2]}" == "$height" ]]; then
            dimensions="$(magick identify -format '%wx%h' "$png")"
            if [[ "$dimensions" == "${width}x${height}" ]]; then
                printf '%s\n' "$png"
                return
            fi
        fi
    done

    return 1
}

source_png=""
if [[ -f "$icons_dir/3DToLD_icon_256x256.png" ]]; then
    source_png="$icons_dir/3DToLD_icon_256x256.png"
else
    largest_area=0
    for png in "$icons_dir"/3DToLD_icon_*.png; do
        [[ -f "$png" ]] || continue
        dimensions="$(magick identify -format '%wx%h' "$png")"
        if [[ "$dimensions" =~ ^([0-9]+)x([0-9]+)$ ]] &&
           [[ "${BASH_REMATCH[1]}" == "${BASH_REMATCH[2]}" ]]; then
            area=$((${BASH_REMATCH[1]} * ${BASH_REMATCH[2]}))
            if (( area > largest_area)); then
                largest_area="$area"
                source_png="$png"
            fi
        fi
    done
fi

if [[ -z "$source_png" ]] || [[ ! -f "$source_png" ]]; then
    echo "No suitable source PNG found in $icons_dir." >&2
    exit 1
fi

flat_master="$work_dir/flat-master.png"
if ! magick "$source_png" -background "$color" -alpha background -alpha remove -alpha off -depth 8 "$flat_master"; then
    echo "Could not create an image using color '$color'. Check that it is a valid ImageMagick color." >&2
    exit 1
fi

flat_exact() {
    local source="$1"
    local width="$2"
    local height="$3"
    local output="$work_dir/exact-${width}x${height}.png"

    if [[ ! -f "$output" ]]; then
        magick "$source" -background "$color" -alpha background -alpha remove -alpha off -depth 8 "$output"
    fi
    printf '%s\n' "$output"
}

make_entry() {
    local icon_name="$1"
    local width="$2"
    local height="$3"
    local exact_source flat_source

    if exact_source="$(find_exact_source "$width" "$height")"; then
        flat_source="$(flat_exact "$exact_source" "$width" "$height")"
        echo "Using exact ${width}x${height} source: $(basename "$exact_source")"
    else
        flat_source="$flat_master"
    fi

    magick "$flat_source" -resize "${width}x${height}!" "$iconset/$icon_name"
}

make_entry "icon_16x16.png" 16 16
make_entry "icon_32x32.png" 32 32
make_entry "icon_16x16@2x.png" 32 32
make_entry "icon_32x32@2x.png" 64 64
make_entry "icon_128x128.png" 128 128
make_entry "icon_256x256.png" 256 256
make_entry "icon_128x128@2x.png" 256 256
make_entry "icon_512x512.png" 512 512
make_entry "icon_256x256@2x.png" 512 512
make_entry "icon_512x512@2x.png" 1024 1024

mkdir -p "$(dirname "$output")"
iconutil -c icns "$iconset" -o "$output"

echo "Generated $output with background $color"
