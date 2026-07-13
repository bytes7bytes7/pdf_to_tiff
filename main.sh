#!/bin/bash
# === Запуск всех фреймов ===
# Или запускайте по отдельности:
#   ./frame_210x280.sh
#   ./frame_210x340.sh

set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "🚀 Запускаем все фреймы..."
echo ""

"${SCRIPT_DIR}/frame_210x280.sh"
echo ""
"${SCRIPT_DIR}/frame_210x340.sh"

echo ""
echo "============================================"
echo "  ✅ ВСЁ ГОТОВО"
echo "============================================"
ls -lh "${SCRIPT_DIR}/print_output/"*.tiff 2>/dev/null || echo "(нет TIFF-файлов)"