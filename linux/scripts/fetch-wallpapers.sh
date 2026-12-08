#!/usr/bin/env bash
# Downloads the Poly Haven panoramas and renders the time-of-day sets that
# tod-wallpaper reads. Sources and licence: ../wallpapers/sources.md
# Skips pictures that exist. Needs curl, ffmpeg and ImageMagick 7.
set -euo pipefail

out=${1:-$HOME/.local/share/tod-wallpaper}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# render <set/phase> <asset> <yaw> <pitch> [ImageMagick colour grade...]
render() {
  local dest=$out/$1.jpg asset=$2 yaw=$3 pitch=$4
  shift 4
  [[ -s $dest ]] && return
  echo "$dest"
  mkdir -p "$(dirname "$dest")"
  [[ -s $tmp/$asset.jpg ]] || curl -fsSL -o "$tmp/$asset.jpg" \
    "https://dl.polyhaven.org/file/ph-assets/HDRIs/extra/Tonemapped%20JPG/$asset.jpg"
  ffmpeg -nostdin -loglevel error -y -i "$tmp/$asset.jpg" \
    -vf "v360=e:flat:yaw=$yaw:pitch=$pitch:h_fov=100:v_fov=67.7:w=1920:h=1080:interp=lanczos" \
    -frames:v 1 -q:v 2 "$tmp/view.jpg"
  if (($#)); then
    magick "$tmp/view.jpg" "$@" -quality 92 "$tmp/view.jpg"
  fi
  mv "$tmp/view.jpg" "$dest"
}

render lakeside/dawn lakeside_dawn 22 0 -sigmoidal-contrast 3,55% -modulate 82,105 \
  -channel B -evaluate multiply 1.05 +channel
render lakeside/day lakeside_sunrise 22 0 -sigmoidal-contrast 3,55% -modulate 97,112
render lakeside/dusk lakeside_dawn 22 0 -sigmoidal-contrast 3,55% -modulate 80,115 \
  -channel R -evaluate multiply 1.12 -channel B -evaluate multiply 0.82 +channel
render lakeside/night lakeside_night 22 0 -sigmoidal-contrast 3,55% -modulate 48,90 \
  -channel R -evaluate multiply 0.82 -channel B -evaluate multiply 1.18 +channel

render coast/dawn umhlanga_sunrise 36 -4
render coast/day simons_town_rocks 45 -6 -sigmoidal-contrast 2,55% -modulate 95,108
render coast/dusk victoria_sunset 70 0 -sigmoidal-contrast 3,60% -modulate 88,115 \
  -channel R -evaluate multiply 1.08 -channel B -evaluate multiply 0.88 +channel
render coast/night golden_bay -150 0 -modulate 80,100
