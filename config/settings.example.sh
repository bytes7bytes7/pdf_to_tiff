# === Пример конфигурации ===
# Скопируйте этот файл в config/settings.sh и заполните своими значениями:
#   cp config/settings.example.sh config/settings.sh

# Токен Figma (личный access token)
FIGMA_TOKEN="your_figma_personal_access_token_here"

# Ключ файла Figma
FILE_KEY="abc123DEF456"

# Фрейм 1 — полотно 210×280 см
NODE_ID_1="1:2"
WIDTH_CM_1=280
HEIGHT_CM_1=210

# Фрейм 2 — полотно 210×340 см
NODE_ID_2="3:4"
WIDTH_CM_2=340
HEIGHT_CM_2=210

# === Общие настройки ===
DPI=300
CMYK_PROFILE="/System/Library/ColorSync/Profiles/Generic CMYK Profile.icc"
OUTPUT_DIR="./print_output"
