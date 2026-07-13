#!/bin/bash
# === ОБЩАЯ БИБЛИОТЕКА ===
# Подгружается скриптами frame_*.sh

set -e

# --- Загрузка конфигурации ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
CONFIG_FILE="${ROOT_DIR}/config/settings.sh"

if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    echo "❌ Файл конфигурации не найден: $CONFIG_FILE"
    echo "   Создайте его из примера:"
    echo "   cp config/settings.example.sh config/settings.sh"
    echo "   и заполните своими значениями."
    exit 1
fi

# --- Проверка обязательных переменных ---
: "${FIGMA_TOKEN:?Укажите FIGMA_TOKEN в config/settings.sh}"
: "${FILE_KEY:?Укажите FILE_KEY в config/settings.sh}"
: "${DPI:=300}"
: "${CMYK_PROFILE:?Укажите CMYK_PROFILE в config/settings.sh}"
: "${OUTPUT_DIR:=./print_output}"

mkdir -p "$OUTPUT_DIR"

# --- Функция: см → пиксели ---
cm_to_px() {
    # $1 = см, $2 = DPI
    echo "scale=0; ($1 * $2) / 2.54" | bc
}

# --- Функция: экспорт Figma → PDF ---
export_figma_pdf() {
    local node_id="$1"
    local output="$2"

    echo "→ Запрашиваем экспорт node ${node_id}..."

    local image_url
    image_url=$(curl -s -H "X-Figma-Token: $FIGMA_TOKEN" \
        "https://api.figma.com/v1/images/${FILE_KEY}?ids=${node_id}&format=pdf" \
        | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['images']['${node_id}'])")

    if [ "$image_url" = "None" ] || [ -z "$image_url" ]; then
        echo "❌ Ошибка: не удалось получить URL для node ${node_id}"
        exit 1
    fi

    curl -s -o "$output" "$image_url"
    echo "✓ PDF сохранён: $output"
}

# --- Функция: PDF → CMYK TIFF ---
pdf_to_cmyk_tiff() {
    local pdf="$1"
    local tiff="$2"
    local width_px="$3"
    local height_px="$4"

    echo "→ Растеризуем ${width_px}×${height_px} px (${DPI} DPI)..."

    magick \
        -density "$DPI" \
        "$pdf" \
        -resize "${width_px}x${height_px}!" \
        -profile "$CMYK_PROFILE" \
        -compress LZW \
        -units PixelsPerInch \
        -density "$DPI" \
        "$tiff"

    local filesize
    filesize=$(du -h "$tiff" | cut -f1)
    echo "✓ Готово: $tiff ($filesize)"
}

# --- Функция: обработка одного фрейма ---
process_frame() {
    local name="$1"
    local node_id="$2"
    local width_cm="$3"
    local height_cm="$4"

    echo "============================================"
    echo "  ${name} — полотно ${width_cm}×${height_cm} см"
    echo "============================================"

    local w_px
    local h_px
    w_px=$(cm_to_px "$width_cm" "$DPI")
    h_px=$(cm_to_px "$height_cm" "$DPI")
    echo "  Размер: ${w_px}×${h_px} px (~$(( w_px * h_px / 1000000 )) Мп)"

    local pdf_file="${OUTPUT_DIR}/${name}_export.pdf"
    local tiff_file="${OUTPUT_DIR}/${name}_${width_cm}x${height_cm}cm_${DPI}dpi_cmyk.tiff"

    export_figma_pdf "$node_id" "$pdf_file"
    pdf_to_cmyk_tiff "$pdf_file" "$tiff_file" "$w_px" "$h_px"
}
