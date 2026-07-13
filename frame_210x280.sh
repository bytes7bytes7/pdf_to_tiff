#!/bin/bash
# === Фрейм 210×280 см ===
source "$(dirname "$0")/lib/common.sh"

: "${NODE_ID_1:?Укажите NODE_ID_1 в config/settings.sh}"
: "${WIDTH_CM_1:=280}"
: "${HEIGHT_CM_1:=210}"

process_frame "frame1" "$NODE_ID_1" "$WIDTH_CM_1" "$HEIGHT_CM_1"

log ""
log "✅ Готово: $(ls "${OUTPUT_DIR}"/tiff/frame1_*.tiff 2>/dev/null)"
