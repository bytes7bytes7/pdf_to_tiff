#!/bin/bash
# === Конвертация PDF → CMYK TIFF ===
# Использование:
#   ./main.sh --width <см> --height <см> [--dpi <dpi>] [путь_к_pdf]
#
# Примеры:
#   ./main.sh --width 280 --height 210                    # DPI=300 (по умолчанию)
#   ./main.sh -w 340 -h 210 -d 150                        # DPI=150
#   ./main.sh --width 280 --height 210 путь/к/файлу.pdf   # использует указанный PDF
source "$(dirname "$0")/lib/common.sh"

usage() {
    echo "Использование: $0 --width <см> --height <см> [--dpi <dpi>] [путь_к_pdf]"
    echo ""
    echo "Параметры:"
    echo "  -w, --width   Ширина полотна в сантиметрах (обязательно)"
    echo "  -h, --height  Высота полотна в сантиметрах (обязательно)"
    echo "  -d, --dpi     Разрешение растеризации (по умолчанию: 300)"
    echo ""
    echo "Примеры:"
    echo "  $0 --width 280 --height 210"
    echo "  $0 -w 340 -h 210 -d 150 path/to/file.pdf"
    exit 1
}

WIDTH_CM=""
HEIGHT_CM=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        -w|--width)
            WIDTH_CM="$2"
            shift 2
            ;;
        -h|--height)
            HEIGHT_CM="$2"
            shift 2
            ;;
        -d|--dpi)
            DPI="$2"
            shift 2
            ;;
        --help)
            usage
            ;;
        -*)
            echo "❌ Неизвестный параметр: $1"
            usage
            ;;
        *)
            break
            ;;
    esac
done

if [ -z "$WIDTH_CM" ] || [ -z "$HEIGHT_CM" ]; then
    echo "❌ Укажите --width и --height (оба обязательны)"
    echo ""
    usage
fi

PDF_PATH="${1:-}"

process_frame "frame" "$WIDTH_CM" "$HEIGHT_CM" "$PDF_PATH"

log ""
log "✅ Готово: $(ls -t "${OUTPUT_DIR}"/tiff/*.tiff 2>/dev/null | head -1)"
