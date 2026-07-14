# Figma → CMYK TIFF

Конвертация PDF, экспортированных из Figma, в CMYK TIFF для широкоформатной печати.

Размеры полотна передаются как именованные параметры при запуске:

```bash
./main.sh --width <см> --height <см> [--dpi <dpi>] [путь_к_pdf]
```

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

# 3. Положи PDF в input/

# 4. Запусти конвертацию с нужными размерами полотна
./main.sh --width 280 --height 210                    # 280×210 см, DPI=300 (по умолчанию)
./main.sh -w 340 -h 210 -d 150                        # DPI=150

# Или укажи путь к PDF явно
./main.sh --width 280 --height 210 path/to/my_frame.pdf
```

## Структура проекта

```
.
├── main.sh                 # Основной скрипт (ширина и высота — параметры)
├── config/
│   ├── settings.example.sh # Пример конфигурации
│   └── settings.sh         # Локальный конфиг (не коммитится в Git)
├── lib/
│   └── common.sh           # Общая библиотека: логгирование, растеризация, превью
├── input/                  # Исходные PDF
└── output/                 # Результаты конвертации
    ├── tiff/               # Готовые CMYK TIFF
    └── jpg/                # sRGB превью для просмотра
```

## Конфигурация

Все настройки в `config/settings.sh`:

| Переменная | По умолчанию | Описание |
|---|---|---|
| `DPI` | 300 | Разрешение растеризации |
| `CMYK_PROFILE` | Generic CMYK Profile.icc | Путь к CMYK ICC-профилю |
| `INPUT_DIR` | `./input` | Директория с исходными PDF |
| `OUTPUT_DIR` | `./output` | Директория для результатов |

DPI также можно переопределить через параметр `--dpi`:

```bash
./main.sh --width 280 --height 210 --dpi 150
```
