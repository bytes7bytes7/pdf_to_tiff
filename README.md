# Figma → CMYK TIFF

Конвертация PDF, экспортированных из Figma, в CMYK TIFF для широкоформатной печати.

Поддерживаемые ОС: **macOS** • **Windows** (Git Bash)

Размеры полотна передаются как именованные параметры при запуске:

```bash
./main.sh --width <см> --height <см> --pdf <путь> [--dpi <dpi>]
```

## Возможности

- Растеризация PDF → CMYK TIFF (LZW-сжатие, 8 бит/канал)
- Суперсэмплинг (2×DPI) для качественного сглаживания
- Генерация sRGB JPEG-превью для быстрого просмотра
- Автоматический расчёт пикселей из сантиметров с учётом DPI
- Кроссплатформенность: авто-определение ОС и путей к ICC-профилям

## Зависимости

- [ImageMagick](https://imagemagick.org) (`magick`) — растеризация и конвертация
- `awk` — есть по умолчанию на всех платформах
- **Windows**: [Git Bash](https://git-scm.com) (входит в Git for Windows)

### Установка ImageMagick

| ОС | Команда |
|----|---------|
| macOS | `brew install imagemagick` |
| Windows | [Скачать с imagemagick.org](https://imagemagick.org/script/download.php#windows). При установке отметить «Install legacy utilities» и «Add to PATH». Перезапустить Git Bash. |

## Быстрый старт

```bash
# 1. Создай конфиг из примера
cp config/settings.example.sh config/settings.sh

# 2. CMYK_PROFILE можно оставить пустым — скрипт сам найдёт подходящий для твоей ОС.
#    Если авто-детект не сработал, укажи путь в config/settings.sh вручную:
#    macOS:   /System/Library/ColorSync/Profiles/Generic CMYK Profile.icc
#    Windows: /c/Windows/System32/spool/drivers/color/USWebCoatedSWOP.icc

# 3. Положи PDF в input/

# 4. Запусти конвертацию с нужными размерами полотна
./main.sh --width 280 --height 210 --pdf input/frame.pdf
./main.sh -w 340 -h 210 -p my.pdf -d 150              # DPI=150
```

## Структура проекта

```
.
├── main.sh                 # Основной скрипт (ширина и высота — параметры)
├── config/
│   ├── settings.example.sh # Пример конфигурации
│   └── settings.sh         # Локальный конфиг (не коммитится в Git)
├── lib/
│   ├── common.sh           # Общая библиотека: логгирование, растеризация, превью
│   └── platform/           # Платформенный слой
│       ├── detect.sh       # Определение ОС (darwin / windows)
│       ├── darwin.sh       # Дефолты для macOS
│       └── windows.sh      # Дефолты для Windows (Git Bash)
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
| `CMYK_PROFILE` | *(авто)* | Путь к CMYK ICC-профилю. Пустая строка = авто-определение под ОС |
| `INPUT_DIR` | `./input` | Директория с исходными PDF |
| `OUTPUT_DIR` | `./output` | Директория для результатов |

DPI также можно переопределить через параметр `--dpi`:

```bash
./main.sh --width 280 --height 210 --dpi 150
```

## Добавление новой ОС

Чтобы добавить поддержку новой платформы:

1. Создать `lib/platform/<имя>.sh` с переменной `DEFAULT_CMYK_PROFILE`
2. Добавить `case`-ветку в `lib/platform/detect.sh`
3. При необходимости — инструкции по установке зависимостей в `check_deps()` (`lib/common.sh`)
