#!/usr/bin/env bash
# Downloads Poly Haven panoramas and Wikimedia Commons and Pexels photos and renders the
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

# photo <set/phase> <crop-top> <url>: scale to 1920 wide, keep 1080 rows
photo() {
  local dest=$out/$1.jpg top=$2 url=$3
  [[ -s $dest ]] && return
  echo "$dest"
  mkdir -p "$(dirname "$dest")"
  # Wikimedia refuses requests without a descriptive User-Agent
  curl -fsSL -A 'fetch-wallpapers/1.0' -o "$tmp/photo.jpg" "$url"
  magick "$tmp/photo.jpg" -resize '1920x1080^' -crop "1920x1080+0+$top" +repage -quality 94 "$tmp/view.jpg"
  mv "$tmp/view.jpg" "$dest"
}

# view <set/phase> <source> <distortion> <points> <url>: warp into a 1920x1080 picture, so that
# several photos of one view line up. <distortion> and <points> are ImageMagick -distort arguments:
# "source-x,y output-x,y" pairs, after the order for Polynomial.
# Phases with the same <source> share one download.
view() {
  local dest=$out/$1.jpg src=$tmp/$2.jpg method=$3 points=$4 url=$5
  [[ -s $dest ]] && return
  echo "$dest"
  mkdir -p "$(dirname "$dest")"
  [[ -s $src ]] || curl -fsSL -A 'fetch-wallpapers/1.0' -o "$src" "$url"
  magick "$src" -auto-orient -define distort:viewport=1920x1080+0+0 -distort "$method" "$points" \
    +repage -quality 94 "$tmp/view.jpg"
  mv "$tmp/view.jpg" "$dest"
}

commons=https://upload.wikimedia.org/wikipedia/commons
pexels=https://images.pexels.com/photos
photo mix/dawn 100 "$commons/3/3c/Astronaut_Bob_Hines_took_this_picture_of_the_waning_crescent_moon_on_May_8%2C_2022_%28waning-crescent-moon%29.jpg"
photo mix/morning 78 "$commons/7/7d/Chimney_Rock_Trail_Point_Reyes_December_2016_panorama_1.jpg"
photo mix/day 98 "$commons/2/25/ISS046-E-3699.JPG"
photo mix/afternoon 88 "$commons/4/47/Olkhon_Island%2C_Capes%2C_cliffs_at_sunset%2C_Lake_Baikal%2C_Russia.jpg"
photo mix/dusk 100 "$pexels/7526795/pexels-photo-7526795.jpeg"
photo mix/night 100 "$pexels/2105239/pexels-photo-2105239.jpeg"

# Hakodate from Mount Hakodate, four photographers. The control points come from feature matching
# on the originals: a cubic warp (which also absorbs lens distortion) onto the day photo's view.
hakodate_day=(day Perspective "
    543.0,780.0 0,0  3087.0,780.0 1920,0  3087.0,2211.0 1920,1080  543.0,2211.0 0,1080"
  "$commons/7/73/View_from_Mt.Hakodate_%28Hakodateyama%29%2CHakodate_Hokkaido%2C_Japan_27_April_2016_-_panoramio.jpg")
hakodate_sunset=(sunset Polynomial "3
    1515.9,1070.3 0,0  2489.8,1051.5 480,0  3515.3,1037.2 960,0  4548.8,1028.5 1440,0  5546.5,1026.5 1920,0
    1528.1,1812.0 0,360  2517.9,1813.8 480,360  3557.4,1810.2 960,360  4602.8,1802.2 1440,360  5610.7,1790.9 1920,360
    1552.8,2567.3 0,720  2550.8,2588.8 480,720  3596.6,2594.8 960,720  4646.4,2586.5 1440,720  5656.6,2564.8 1920,720
    1597.9,3315.4 0,1080  2596.5,3355.5 480,1080  3640.9,3370.2 960,1080  4687.4,3360.5 1440,1080  5692.3,3327.4 1920,1080"
  "$commons/9/94/View_from_Mt.Hakodate_in_sunset_time.jpg")
hakodate_blue=(blue Polynomial "3
    60.5,77.4 0,0  1521.4,73.3 480,0  2920.2,58.8 960,0  4263.5,35.9 1440,0  5557.6,6.3 1920,0
    195.1,1155.1 0,360  1600.5,1130.3 480,360  2948.6,1097.5 960,360  4245.7,1058.4 1440,360  5498.4,1015.0 1920,360
    310.0,2156.1 0,720  1664.3,2112.7 480,720  2965.9,2063.5 960,720  4221.2,2010.3 1440,720  5436.8,1955.1 1920,720
    411.5,3085.6 0,1080  1718.9,3025.7 480,1080  2978.4,2962.2 960,1080  4196.3,2896.9 1440,1080  5379.2,2831.8 1920,1080"
  "$commons/8/82/2017-04-28_View_from_Mount_Hakodate_at_night.jpg")
hakodate_night=(night Polynomial "3
    1284.5,740.1 0,0  2133.7,711.1 480,0  3029.6,682.5 960,0  3957.6,655.5 1440,0  4903.2,631.2 1920,0
    1331.6,1381.0 0,360  2173.4,1369.1 480,360  3062.3,1354.3 960,360  3983.8,1337.9 1440,360  4923.1,1321.2 1920,360
    1373.6,2008.7 0,720  2206.2,2014.5 480,720  3086.3,2014.2 960,720  3999.3,2009.1 1440,720  4930.6,2000.4 1920,720
    1421.6,2613.9 0,1080  2243.2,2638.0 480,1080  3112.7,2652.8 960,1080  4015.5,2659.6 1440,1080  4937.0,2659.6 1920,1080"
  "$commons/6/66/Mount-Hakodate_Night-view.jpg")
view hakodate/dawn "${hakodate_blue[@]}"
view hakodate/day "${hakodate_day[@]}"
view hakodate/sunset "${hakodate_sunset[@]}"
view hakodate/dusk "${hakodate_blue[@]}"
view hakodate/night "${hakodate_night[@]}"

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
