#!/bin/bash
set -e

# === НАСТРОЙКИ ===
FIGMA_TOKEN="${FIGMA_TOKEN:?Укажите FIGMA_TOKEN}"
FILE_KEY="abc123DEF456"           # замените на ваш

# Фрейм 1 — полотно 210×280 см
NODE_ID_1="1:2"                   # замените на node-id первого фрейма
WIDTH_CM_1=280
HEIGHT_CM_1=210

# Фрейм 2 — полотно 210×340 см
NODE_ID_2="3:4"                   # замените на node-id второго фрейма
WIDTH_CM_2=340
HEIGHT_CM_2=210

DPI=300
CMYK_PROFILE="/System/Library/ColorSync/Profiles/Generic CMYK Profile.icc"
OUTPUT_DIR="./print_output"

mkdir -p "$OUTPUT_DIR"

# === ФУНКЦИЯ: см → пиксели ===
cm_to_px() {
    # $1 = см, $2 = DPI
    # Результат через bc с округлением
    echo "scale=0; ($1 * $2) / 2.54" | bc
}

# === ФУНКЦИЯ: экспорт Figma → PDF ===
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

# === ФУНКЦИЯ: PDF → CMYK TIFF 300 DPI ===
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

# =====================================================
# === ФРЕЙМ 1: 210 × 280 см ===
# =====================================================
echo "============================================"
echo "  ФРЕЙМ 1 — полотно ${WIDTH_CM_1}×${HEIGHT_CM_1} см"
echo "============================================"

W1_PX=$(cm_to_px "$WIDTH_CM_1" "$DPI")
H1_PX=$(cm_to_px "$HEIGHT_CM_1" "$DPI")
echo "  Размер: ${W1_PX}×${H1_PX} px (~$(( W1_PX * H1_PX / 1000000 )) Мп)"

PDF1="${OUTPUT_DIR}/frame1_export.pdf"
TIFF1="${OUTPUT_DIR}/frame1_${WIDTH_CM_1}x${HEIGHT_CM_1}cm_${DPI}dpi_cmyk.tiff"

export_figma_pdf "$NODE_ID_1" "$PDF1"
pdf_to_cmyk_tiff "$PDF1" "$TIFF1" "$W1_PX" "$H1_PX"

# =====================================================
# === ФРЕЙМ 2: 210 × 340 см ===
# =====================================================
echo ""
echo "============================================"
echo "  ФРЕЙМ 2 — полотно ${WIDTH_CM_2}×${HEIGHT_CM_2} см"
echo "============================================"

W2_PX=$(cm_to_px "$WIDTH_CM_2" "$DPI")
H2_PX=$(cm_to_px "$HEIGHT_CM_2" "$DPI")
echo "  Размер: ${W2_PX}×${H2_PX} px (~$(( W2_PX * H2_PX / 1000000 )) Мп)"

PDF2="${OUTPUT_DIR}/frame2_export.pdf"
TIFF2="${OUTPUT_DIR}/frame2_${WIDTH_CM_2}x${HEIGHT_CM_2}cm_${DPI}dpi_cmyk.tiff"

export_figma_pdf "$NODE_ID_2" "$PDF2"
pdf_to_cmyk_tiff "$PDF2" "$TIFF2" "$W2_PX" "$H2_PX"

echo ""
echo "============================================"
echo "  ✅ ВСЁ ГОТОВО"
echo "============================================"
ls -lh "${OUTPUT_DIR}/"*.tiff