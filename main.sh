#!/bin/bash
# === Конвертация PDF → CMYK TIFF ===
# Использование:
#   ./main.sh --width <см> --height <см> --pdf <путь> [--dpi <dpi>]
#
# Примеры:
#   ./main.sh --width 280 --height 210 --pdf input/frame.pdf
#   ./main.sh -w 340 -h 210 -p my.pdf -d 150              # DPI=150
source "$(dirname "$0")/lib/common.sh"

usage() {
    echo "Использование: $0 --width <см> --height <см> --pdf <путь> [--dpi <dpi>]"
    echo ""
    echo "Параметры:"
    echo "  -w, --width   Ширина полотна в сантиметрах (обязательно)"
    echo "  -h, --height  Высота полотна в сантиметрах (обязательно)"
    echo "  -p, --pdf     Путь к исходному PDF (обязательно)"
    echo "  -d, --dpi     Разрешение растеризации (по умолчанию: 300)"
    echo ""
    echo "Примеры:"
    echo "  $0 --width 280 --height 210 --pdf input/frame.pdf"
    echo "  $0 -w 340 -h 210 -p my.pdf -d 150"
    exit 1
}

WIDTH_CM=""
HEIGHT_CM=""
PDF_PATH=""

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
        -p|--pdf)
            PDF_PATH="$2"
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
            echo "❌ Неизвестный параметр: $1"
            usage
            ;;
    esac
done

if [ -z "$WIDTH_CM" ] || [ -z "$HEIGHT_CM" ] || [ -z "$PDF_PATH" ]; then
    echo "❌ Укажите --width, --height и --pdf (все обязательны)"
    echo ""
    usage
fi

process_frame "frame" "$WIDTH_CM" "$HEIGHT_CM" "$PDF_PATH"

log ""
log "✅ Готово: $(ls -t "${OUTPUT_DIR}"/tiff/*.tiff 2>/dev/null | head -1)"
