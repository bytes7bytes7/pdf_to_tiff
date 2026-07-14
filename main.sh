#!/bin/bash
# === Конвертация PDF → CMYK TIFF ===
# Использование:
#   ./main.sh <ширина_см> <высота_см> [путь_к_pdf]
#
# Примеры:
#   ./main.sh 280 210                    # ищет input/frame.pdf
#   ./main.sh 340 210                    # ищет input/frame.pdf
#   ./main.sh 280 210 путь/к/файлу.pdf   # использует указанный PDF
source "$(dirname "$0")/lib/common.sh"

if [ $# -lt 2 ]; then
    echo "Использование: $0 <ширина_см> <высота_см> [путь_к_pdf]"
    echo ""
    echo "Примеры:"
    echo "  $0 280 210"
    echo "  $0 340 210 path/to/file.pdf"
    exit 1
fi

WIDTH_CM="$1"
HEIGHT_CM="$2"

process_frame "frame" "$WIDTH_CM" "$HEIGHT_CM" "${3:-}"

log ""
log "✅ Готово: $(ls -t "${OUTPUT_DIR}"/tiff/*.tiff 2>/dev/null | head -1)"
