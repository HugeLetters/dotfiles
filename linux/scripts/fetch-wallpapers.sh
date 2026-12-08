#!/usr/bin/env bash
# Downloads Poly Haven panoramas and Wikimedia Commons photos and renders the
# time-of-day sets that tod-wallpaper reads. Sources and licences: ../wallpapers/sources.md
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

# photo <set/phase> <crop-top> <Commons path>: scale to 1920 wide, keep 1080 rows
photo() {
  local dest=$out/$1.jpg top=$2 path=$3
  [[ -s $dest ]] && return
  echo "$dest"
  mkdir -p "$(dirname "$dest")"
  # Wikimedia refuses requests without a descriptive User-Agent
  curl -fsSL -A 'fetch-wallpapers/1.0' -o "$tmp/photo.jpg" "https://upload.wikimedia.org/wikipedia/commons/$path"
  magick "$tmp/photo.jpg" -resize '1920x1080^' -crop "1920x1080+0+$top" +repage -quality 94 "$tmp/view.jpg"
  mv "$tmp/view.jpg" "$dest"
}

photo mix/dawn 100 '3/3c/Astronaut_Bob_Hines_took_this_picture_of_the_waning_crescent_moon_on_May_8%2C_2022_%28waning-crescent-moon%29.jpg'
photo mix/morning 78 '7/7d/Chimney_Rock_Trail_Point_Reyes_December_2016_panorama_1.jpg'
photo mix/day 98 '2/25/ISS046-E-3699.JPG'
photo mix/afternoon 88 '4/47/Olkhon_Island%2C_Capes%2C_cliffs_at_sunset%2C_Lake_Baikal%2C_Russia.jpg'
photo mix/dusk 170 '5/58/Iss072e189824_%28Nov_17%2C_2024%29_--_As_the_International_Space_Station_soared_257_miles_above%2C_NASA_astronaut_Suni_Williams_captured_this_image_of_Florida_at_night.jpg'
photo mix/night 99 'c/c4/ISS-43_Earth_sunrise%2C_aurora_and_sparling_cities_in_northern_Europe.jpg'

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
