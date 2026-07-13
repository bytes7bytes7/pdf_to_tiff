#!/bin/bash
# === ОБЩАЯ БИБЛИОТЕКА ===
# Подгружается скриптами frame_*.sh

set -e

# --- Логирование с меткой времени ---
log() { printf '[%s] %s\n' "$(date '+%H:%M:%S')" "$*"; }

# --- Загрузка конфигурации ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
CONFIG_FILE="${ROOT_DIR}/config/settings.sh"

if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    log "❌ Файл конфигурации не найден: $CONFIG_FILE"
    log "   Создайте его из примера:"
    log "   cp config/settings.example.sh config/settings.sh"
    log "   и заполните своими значениями."
    exit 1
fi

# --- Проверка обязательных переменных ---
: "${DPI:=300}"
: "${CMYK_PROFILE:?Укажите CMYK_PROFILE в config/settings.sh}"
: "${OUTPUT_DIR:=./print_output}"

mkdir -p "$OUTPUT_DIR"/{pdf,tiff,jpg}

# --- Функция: см → пиксели ---
cm_to_px() {
    # $1 = см, $2 = DPI
    echo "scale=0; ($1 * $2) / 2.54" | bc
}

# --- Функция: PDF → CMYK TIFF ---
pdf_to_cmyk_tiff() {
    local pdf="$1"
    local tiff="$2"
    local width_px="$3"
    local height_px="$4"

    local supersample_dpi=$((DPI * 2))
    log "→ Растеризуем ${width_px}×${height_px} px (${DPI} DPI, суперсэмплинг ${supersample_dpi} DPI)..."

    magick \
        -density "$supersample_dpi" \
        "$pdf" \
        -resample "$DPI" \
        -resize "${width_px}x${height_px}!" \
        -filter Lanczos \
        -background white \
        -flatten \
        -alpha off \
        -colorspace CMYK \
        -profile "$CMYK_PROFILE" \
        -depth 8 \
        -compress LZW \
        -units PixelsPerInch \
        -density "$DPI" \
        "$tiff"

    local filesize
    filesize=$(du -h "$tiff" | cut -f1)
    log "✓ Готово: $tiff ($filesize)"
}

# --- Функция: создание sRGB-превью для просмотра на macOS ---
generate_preview() {
    local tiff="$1"
    local basename="${tiff##*/}"
    local preview="${OUTPUT_DIR}/jpg/${basename%.tiff}_preview.jpg"

    log "→ Создаём превью (sRGB JPEG)..."
    magick "$tiff" \
        -colorspace sRGB \
        -resize 1920x \
        -quality 85 \
        "$preview"
    log "✓ Превью: $preview"
}

# --- Функция: обработка одного фрейма ---
# Аргументы: name width_cm height_cm [pdf_path]
#   pdf_path — путь к PDF (по умолчанию: print_output/pdf/<name>.pdf)
process_frame() {
    local name="$1"
    local width_cm="$2"
    local height_cm="$3"
    local pdf_file="${4:-${OUTPUT_DIR}/pdf/${name}.pdf}"

    log "============================================"
    log "  ${name} — полотно ${width_cm}×${height_cm} см"
    log "============================================"

    local w_px
    local h_px
    w_px=$(cm_to_px "$width_cm" "$DPI")
    h_px=$(cm_to_px "$height_cm" "$DPI")
    log "  Размер: ${w_px}×${h_px} px (~$(( w_px * h_px / 1000000 )) Мп)"

    if [ ! -f "$pdf_file" ]; then
        log "❌ PDF не найден: $pdf_file"
        log "   Использование: $0 [путь_к_pdf]"
        log "   Или положи PDF в ${OUTPUT_DIR}/pdf/${name}.pdf"
        exit 1
    fi
    log "→ Используем PDF: $pdf_file"

    local ts
    ts=$(date '+%Y%m%d_%H%M%S')

    local tiff_file="${OUTPUT_DIR}/tiff/${name}_${ts}_${width_cm}x${height_cm}cm_${DPI}dpi_cmyk.tiff"

    pdf_to_cmyk_tiff "$pdf_file" "$tiff_file" "$w_px" "$h_px"
    generate_preview "$tiff_file"
}
