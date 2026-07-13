#!/bin/bash
# === Фрейм 210×340 см ===
# Использование:
#   ./frame_210x340.sh                    # ищет print_output/pdf/frame2.pdf
#   ./frame_210x340.sh путь/к/файлу.pdf    # использует указанный PDF
source "$(dirname "$0")/lib/common.sh"

: "${WIDTH_CM_2:=340}"
: "${HEIGHT_CM_2:=210}"

process_frame "frame2" "$WIDTH_CM_2" "$HEIGHT_CM_2" "$1"

log ""
log "✅ Готово: $(ls -t "${OUTPUT_DIR}"/tiff/*.tiff 2>/dev/null | head -1)"
