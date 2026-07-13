#!/bin/bash
# === Фрейм 210×340 см ===
source "$(dirname "$0")/lib/common.sh"

: "${NODE_ID_2:?Укажите NODE_ID_2 в config/settings.sh}"
: "${WIDTH_CM_2:=340}"
: "${HEIGHT_CM_2:=210}"

process_frame "frame2" "$NODE_ID_2" "$WIDTH_CM_2" "$HEIGHT_CM_2"

log ""
log "✅ Готово: $(ls "${OUTPUT_DIR}"/tiff/frame2_*.tiff 2>/dev/null)"
