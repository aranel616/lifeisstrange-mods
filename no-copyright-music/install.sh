#!/usr/bin/env bash
# no-copyright-music mod — enable (silence copyrighted music)
# First run: patches files and activates. Subsequent runs: instant swap.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILES_LIST="$SCRIPT_DIR/music_files.txt"

if [[ ! -f "$FILES_LIST" ]]; then
    echo "ERROR: music_files.txt not found in $SCRIPT_DIR"
    exit 1
fi

# Check if any .silent files are missing — need to patch first
needs_patch=0
while IFS= read -r pck; do
    [[ -z "$pck" || "$pck" == \#* ]] && continue
    if [[ ! -f "${pck}.silent" ]]; then
        needs_patch=1
        break
    fi
done < "$FILES_LIST"

if (( needs_patch )); then
    echo "First run: creating silent versions of music files (~872 MB, takes ~30s)..."
    python3 "$SCRIPT_DIR/patch.py"
    echo ""
fi

enabled=0
already=0
missing=0

while IFS= read -r pck; do
    [[ -z "$pck" || "$pck" == \#* ]] && continue

    silent="${pck}.silent"
    original="${pck}.original"

    if [[ ! -f "$silent" ]]; then
        echo "WARN (silent version missing): $(basename "$pck")"
        (( missing++ )) || true
        continue
    fi

    if [[ -f "$original" ]]; then
        echo "SKIP (already enabled): $(basename "$pck")"
        (( already++ )) || true
        continue
    fi

    if [[ ! -f "$pck" ]]; then
        echo "WARN (original not found): $(basename "$pck")"
        (( missing++ )) || true
        continue
    fi

    mv "$pck" "$original"
    mv "$silent" "$pck"
    echo "Enabled: $(basename "$pck")"
    (( enabled++ )) || true
done < "$FILES_LIST"

echo ""
echo "Done. Enabled: $enabled  Already active: $already  Warnings: $missing"
echo "Launch Life is Strange — copyrighted music will play silence."
echo "Run uninstall.sh to restore original music."
