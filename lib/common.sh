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
: "${FIGMA_TOKEN:?Укажите FIGMA_TOKEN в config/settings.sh}"
: "${FILE_KEY:?Укажите FILE_KEY в config/settings.sh}"
: "${DPI:=300}"
: "${CMYK_PROFILE:?Укажите CMYK_PROFILE в config/settings.sh}"
: "${OUTPUT_DIR:=./print_output}"

mkdir -p "$OUTPUT_DIR"/{pdf,tiff,jpg}

# --- Функция: см → пиксели ---
cm_to_px() {
    # $1 = см, $2 = DPI
    echo "scale=0; ($1 * $2) / 2.54" | bc
}

# --- Функция: экспорт Figma → PDF ---
export_figma_pdf() {
    local node_id="$1"
    local output="$2"

    log "→ Запрашиваем экспорт node ${node_id}..."

    local response
    response=$(curl -s -w "\n%{http_code}" -H "X-Figma-Token: $FIGMA_TOKEN" \
        "https://api.figma.com/v1/images/${FILE_KEY}?ids=${node_id}&format=pdf")

    local http_code
    http_code=$(echo "$response" | tail -1)
    local body
    body=$(echo "$response" | sed '$d')

    if [ "$http_code" != "200" ]; then
        log "❌ HTTP ${http_code}: ${body}"
        exit 1
    fi

    local image_url
    image_url=$(echo "$body" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['images']['${node_id}'])")

    if [ "$image_url" = "None" ] || [ -z "$image_url" ]; then
        log "❌ Ошибка: не удалось получить URL для node ${node_id}"
        log "   Ответ API: ${body}"
        exit 1
    fi

    curl -s -o "$output" "$image_url"
    log "✓ PDF сохранён: $output"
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
process_frame() {
    local name="$1"
    local node_id="$2"
    local width_cm="$3"
    local height_cm="$4"

    log "============================================"
    log "  ${name} — полотно ${width_cm}×${height_cm} см"
    log "============================================"

    local w_px
    local h_px
    w_px=$(cm_to_px "$width_cm" "$DPI")
    h_px=$(cm_to_px "$height_cm" "$DPI")
    log "  Размер: ${w_px}×${h_px} px (~$(( w_px * h_px / 1000000 )) Мп)"

    local ts
    ts=$(date '+%Y%m%d_%H%M%S')

    local pdf_file="${OUTPUT_DIR}/pdf/${name}_${ts}_export.pdf"
    local tiff_file="${OUTPUT_DIR}/tiff/${name}_${ts}_${width_cm}x${height_cm}cm_${DPI}dpi_cmyk.tiff"

    export_figma_pdf "$node_id" "$pdf_file"
    pdf_to_cmyk_tiff "$pdf_file" "$tiff_file" "$w_px" "$h_px"
    generate_preview "$tiff_file"
}
