#!/usr/bin/env bash
# Renders a Manim scene in light and dark mode. Run from the project root:
#
#   animations/make.sh animations/integration.py RiemannSums
#   animations/make.sh animations/integration.py RiemannSums -ql   # quick draft
#
# Produces <name>-{light,dark}.{mp4,png} next to the scene file, where <name> is the
# scene name in lower case. The PNG is the last frame, used as the poster.
#
# Manim is taken from $MANIM, otherwise from the project's .venv-manim, otherwise from PATH.
set -euo pipefail
if [ $# -lt 2 ]; then
  sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
fi
file=$1; scene=$2; quality=${3:--qh}
here=$(cd "$(dirname "$0")" && pwd)

manim=${MANIM:-}
if [ -z "$manim" ]; then
  if [ -x .venv-manim/bin/manim ]; then
    manim=$PWD/.venv-manim/bin/manim
  elif command -v manim >/dev/null; then
    manim=$(command -v manim)
  else
    echo "Could not find manim. Set up .venv-manim (see animations/README.md) or set MANIM." >&2
    exit 1
  fi
fi

cd "$(dirname "$file")"
file=$(basename "$file")
name=$(echo "$scene" | tr '[:upper:]' '[:lower:]')
export PYTHONPATH="$here${PYTHONPATH:+:$PYTHONPATH}"

for theme in light dark; do
  # A separate media folder per scene, so several scenes can be rendered at the same time.
  THEME=$theme "$manim" $quality --progress_bar none --media_dir "_media/$name" \
    -o "$name-$theme" "$file" "$scene"
  mp4=$(find "_media/$name/videos" -name "$name-$theme.mp4" -newer "$file" | head -1)
  cp "$mp4" "$name-$theme.mp4"
  ffmpeg -loglevel error -y -sseof -0.1 -i "$name-$theme.mp4" \
    -frames:v 1 -update 1 "$name-$theme.png"
done
ls -la "$name"-*
