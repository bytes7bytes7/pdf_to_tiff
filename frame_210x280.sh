#!/bin/bash
# === Фрейм 210×280 см ===
# Использование:
#   ./frame_210x280.sh                    # ищет print_output/pdf/frame1.pdf
#   ./frame_210x280.sh путь/к/файлу.pdf    # использует указанный PDF
source "$(dirname "$0")/lib/common.sh"

: "${WIDTH_CM_1:=280}"
: "${HEIGHT_CM_1:=210}"

process_frame "frame1" "$WIDTH_CM_1" "$HEIGHT_CM_1" "$1"

log ""
log "✅ Готово: $(ls -t "${OUTPUT_DIR}"/tiff/*.tiff 2>/dev/null | head -1)"
