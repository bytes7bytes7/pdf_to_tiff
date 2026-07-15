#!/bin/bash
# === Конвертация PDF → CMYK TIFF ===
# Использование:
#   ./main.sh --width <см> --height <см> --pdf <путь> [опции]
#
# Примеры:
#   ./main.sh --width 280 --height 210 --pdf input/frame.pdf
#   ./main.sh -w 340 -h 210 -p my.pdf -d 150 -o ./out

# --- Значения по умолчанию ---
DPI=300
CMYK_PROFILE=""
OUTPUT_DIR="./output"
VERBOSE=0

source "$(dirname "$0")/lib/common.sh"

usage() {
    echo "Использование: $0 --width <см> --height <см> --pdf <путь> [опции]"
    echo ""
    echo "Обязательные параметры:"
    echo "  -w, --width          Ширина полотна в сантиметрах"
    echo "  -h, --height         Высота полотна в сантиметрах"
    echo "  -p, --pdf            Путь к исходному PDF"
    echo ""
    echo "Опции:"
    echo "  -d, --dpi            Разрешение растеризации (по умолчанию: 300)"
    echo "  -c, --cmyk-profile   Путь к CMYK ICC-профилю (по умолчанию: авто-детект)"
    echo "  -o, --output-dir     Директория для результатов (по умолчанию: ./output)"
    echo "  -v, --verbose        Подробный вывод ImageMagick (по умолчанию: выкл)"
    echo ""
    echo "Примеры:"
    echo "  $0 --width 280 --height 210 --pdf input/frame.pdf"
    echo "  $0 -w 340 -h 210 -p my.pdf -d 150 -o ./out"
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
        -c|--cmyk-profile)
            CMYK_PROFILE="$2"
            shift 2
            ;;
        -o|--output-dir)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        -v|--verbose)
            VERBOSE=1
            shift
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

# --- Сводка настроек ---
# CMYK_PROFILE уже разрешён внутри common.sh
if [ -z "$CMYK_PROFILE" ]; then
    _cmyk_label="базовая (без профиля)"
elif [ -n "${DEFAULT_CMYK_PROFILE:-}" ] && [ "$CMYK_PROFILE" = "$DEFAULT_CMYK_PROFILE" ]; then
    _cmyk_label="$CMYK_PROFILE (авто)"
else
    _cmyk_label="$CMYK_PROFILE"
fi

log "============================================"
log "  PDF            : $PDF_PATH"
log "  Размер полотна : ${WIDTH_CM} × ${HEIGHT_CM} см"
log "  DPI            : $DPI"
log "  CMYK-профиль   : $_cmyk_label"
log "  Выходная папка : $OUTPUT_DIR"
log "  Verbose        : $([ "$VERBOSE" = "1" ] && echo "вкл" || echo "выкл")"
log "============================================"

process_frame "$WIDTH_CM" "$HEIGHT_CM" "$PDF_PATH"

log ""
log "✅ Готово: $(ls -t "${OUTPUT_DIR}"/tiff/*.tiff 2>/dev/null | head -1)"
