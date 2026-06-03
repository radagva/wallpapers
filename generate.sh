#!/usr/bin/env bash
set -euo pipefail

generate_table() {
  local prefix="$1"
  shift
  local images=("$@")
  local count=${#images[@]}
  [ "$count" -eq 0 ] && return

  echo '<table>'
  local i=0
  while [ "$i" -lt "$count" ]; do
    echo '  <tr>'
    for col in 0 1 2; do
      local idx=$((i + col))
      if [ "$idx" -lt "$count" ]; then
        local img="${images[$idx]}"
        echo "    <td align=\"center\"><img src=\"${prefix}${img}\" alt=\"${img}\" width=\"300\"><br><sub>${img}</sub></td>"
      else
        echo '    <td></td>'
      fi
    done
    echo '  </tr>'
    i=$((i + 3))
  done
  echo '</table>'
}

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Root README
cat > "$ROOT_DIR/README.md" << 'EOF'
# Wallpapers

A collection of wallpapers organized by theme.

EOF

for folder in "$ROOT_DIR"/*/; do
  foldername=$(basename "$folder")
  [ "$foldername" = ".git" ] && continue

  images=()
  while IFS= read -r -d '' f; do
    images+=("$(basename "$f")")
  done < <(find "$folder" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) -print0 | sort -z)

  [ ${#images[@]} -eq 0 ] && continue

  folder_images=()
  for img in "${images[@]}"; do
    folder_images+=("${foldername}/${img}")
  done

  echo "## ${foldername}" >> "$ROOT_DIR/README.md"
  echo "" >> "$ROOT_DIR/README.md"
  generate_table "" "${folder_images[@]}" >> "$ROOT_DIR/README.md"
  echo "" >> "$ROOT_DIR/README.md"

  # Folder README
  cat > "$folder/README.md" <<- EOF
# ${foldername}

EOF
  generate_table "" "${images[@]}" >> "$folder/README.md"
  echo "" >> "$folder/README.md"
done
