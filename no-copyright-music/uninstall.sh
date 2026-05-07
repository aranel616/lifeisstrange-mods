#!/usr/bin/env bash
# no-copyright-music mod — disable (restore original music)
# Restores originals and keeps .silent files for instant re-enable.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILES_LIST="$SCRIPT_DIR/music_files.txt"

if [[ ! -f "$FILES_LIST" ]]; then
    echo "ERROR: music_files.txt not found in $SCRIPT_DIR"
    exit 1
fi

restored=0
already=0
missing=0

while IFS= read -r pck; do
    [[ -z "$pck" || "$pck" == \#* ]] && continue

    original="${pck}.original"
    silent="${pck}.silent"

    if [[ ! -f "$original" ]]; then
        if [[ -f "$pck" && ! -f "$silent" ]]; then
            echo "SKIP (mod not enabled): $(basename "$pck")"
        elif [[ -f "$pck" ]]; then
            echo "SKIP (already restored): $(basename "$pck")"
        else
            echo "WARN (not found): $(basename "$pck")"
            (( missing++ )) || true
        fi
        (( already++ )) || true
        continue
    fi

    mv "$pck" "$silent"
    mv "$original" "$pck"
    echo "Restored: $(basename "$pck")"
    (( restored++ )) || true
done < "$FILES_LIST"

echo ""
echo "Done. Restored: $restored  Already restored: $already  Warnings: $missing"
echo "Restart Life is Strange to hear the original music."
echo "Run install.sh to re-enable the mod (instant — no re-patching needed)."
