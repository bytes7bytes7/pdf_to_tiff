# Figma → CMYK TIFF

Конвертация PDF, экспортированных из Figma, в CMYK TIFF для широкоформатной печати.

Поддерживается два размера полотна:

| Скрипт | Размер полотна |
|---|---|
| `frame_210x280.sh` | 210 × 280 см |
| `frame_210x340.sh` | 210 × 340 см |

Размеры переопределяются через переменные окружения или `config/settings.sh`.

## Возможности

- Растеризация PDF → CMYK TIFF (LZW-сжатие, 8 бит/канал)
- Суперсэмплинг (2×DPI) для качественного сглаживания
- Генерация sRGB JPEG-превью для быстрого просмотра
- Автоматический расчёт пикселей из сантиметров с учётом DPI

## Зависимости

- [ImageMagick](https://imagemagick.org) (`magick`) — растеризация и конвертация
- `bc` — для арифметики в shell

```bash
brew install imagemagick
```

## Быстрый старт

```bash
# 1. Создай конфиг из примера
cp config/settings.example.sh config/settings.sh

# 2. Проверь путь к CMYK-профилю в config/settings.sh
#    По умолчанию: /System/Library/ColorSync/Profiles/Generic CMYK Profile.icc

# 3. Положи PDF в print_output/pdf/
#    frame1.pdf — для 210×280 см
#    frame2.pdf — для 210×340 см

# 4. Запусти конвертацию
./frame_210x280.sh
./frame_210x340.sh

# Или укажи путь к PDF явно
./frame_210x280.sh path/to/my_frame.pdf
```

## Структура проекта

```
.
├── frame_210x280.sh        # Скрипт для фрейма 210×280 см
├── frame_210x340.sh        # Скрипт для фрейма 210×340 см
├── config/
│   ├── settings.example.sh # Пример конфигурации
│   └── settings.sh         # Локальный конфиг (не коммитится в Git)
├── lib/
│   └── common.sh           # Общая библиотека: логгирование, растеризация, превью
└── print_output/           # Результаты конвертации
    ├── pdf/                # Исходные PDF (frame1.pdf, frame2.pdf)
    ├── tiff/               # Готовые CMYK TIFF
    └── jpg/                # sRGB превью для просмотра
```

## Конфигурация

Все настройки в `config/settings.sh`:

| Переменная | По умолчанию | Описание |
|---|---|---|
| `WIDTH_CM_1` | 280 | Ширина фрейма #1 (в см) |
| `HEIGHT_CM_1` | 210 | Высота фрейма #1 (в см) |
| `WIDTH_CM_2` | 340 | Ширина фрейма #2 (в см) |
| `HEIGHT_CM_2` | 210 | Высота фрейма #2 (в см) |
| `DPI` | 300 | Разрешение растеризации |
| `CMYK_PROFILE` | Generic CMYK Profile.icc | Путь к CMYK ICC-профилю |
| `OUTPUT_DIR` | `./print_output` | Директория для результатов |

Переменные можно также задать через окружение перед запуском:

```bash
DPI=150 ./frame_210x280.sh
```
