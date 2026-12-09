#!/usr/bin/env bash
# Builds tests and answer keys into _output/.
#
#   ./build.sh                        all the tests in the folder
#   ./build.sh 2026-11-topic          one test (without .typ)
#   ./build.sh --watch 2026-11-topic  rebuilds every time the file is saved
#
# Uses typst if it is installed, otherwise the typst that comes with Quarto.
set -euo pipefail
cd "$(dirname "$0")"

if command -v typst >/dev/null 2>&1; then TYPST=(typst); else TYPST=(quarto typst); fi
mkdir -p _output

if [[ "${1:-}" == "--watch" ]]; then
  name="${2:?Give the name of the test, for example ./build.sh --watch 2026-11-topic}"
  exec "${TYPST[@]}" watch "$name.typ" "_output/$name.pdf"
fi

if [[ $# -gt 0 ]]; then files=("$1.typ"); else files=($(ls *.typ | grep -v '^template\.typ$')); fi

for file in "${files[@]}"; do
  name="${file%.typ}"
  "${TYPST[@]}" compile "$file" "_output/$name.pdf"
  "${TYPST[@]}" compile --input answers=yes "$file" "_output/$name-answers.pdf"
  echo "Made _output/$name.pdf and _output/$name-answers.pdf"
done
