# === Пример конфигурации ===
# Скопируйте этот файл в config/settings.sh и заполните своими значениями:
#   cp config/settings.example.sh config/settings.sh

# === Общие настройки ===
DPI=300

# CMYK_PROFILE — путь к CMYK ICC-профилю.
# Оставьте пустым для авто-определения под вашу ОС:
#   macOS:   /System/Library/ColorSync/Profiles/Generic CMYK Profile.icc
#   Windows: C:/Windows/System32/spool/drivers/color/...
#   Linux:   /usr/share/color/icc/...
CMYK_PROFILE=""

INPUT_DIR="./input"
OUTPUT_DIR="./output"
