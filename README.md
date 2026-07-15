# PDF → CMYK TIFF

Конвертация PDF в CMYK TIFF для широкоформатной печати.

Поддерживаемые ОС: **macOS** • **Windows** (Git Bash)

Размеры полотна передаются как именованные параметры при запуске:

```bash
./main.sh --width <см> --height <см> --pdf <путь> [опции]
```

### Обязательные параметры

| Флаг | Описание |
|------|----------|
| `-w, --width` | Ширина полотна в сантиметрах |
| `-h, --height` | Высота полотна в сантиметрах |
| `-p, --pdf` | Путь к исходному PDF |

### Опции

| Флаг | По умолчанию | Описание |
|------|-------------|----------|
| `-d, --dpi` | `300` | Разрешение растеризации |
| `-c, --cmyk-profile` | *(авто)* | Путь к CMYK ICC-профилю. Если не указан — авто-определение под ОС |
| `-o, --output-dir` | `./output` | Директория для результатов |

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
# 1. Положи PDF в input/

# 2. Запусти конвертацию с нужными размерами полотна
./main.sh --width 280 --height 210 --pdf input/frame.pdf
./main.sh -w 340 -h 210 -p my.pdf -d 150 -o ./out

# Если авто-детект CMYK-профиля не сработал, укажи путь вручную:
# macOS:   -c "/System/Library/ColorSync/Profiles/Generic CMYK Profile.icc"
# Windows: -c "/c/Windows/System32/spool/drivers/color/USWebCoatedSWOP.icc"
```

## Структура проекта

```
.
├── main.sh                 # Основной скрипт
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

## Добавление новой ОС

Чтобы добавить поддержку новой платформы:

1. Создать `lib/platform/<имя>.sh` с переменной `DEFAULT_CMYK_PROFILE`
2. Добавить `case`-ветку в `lib/platform/detect.sh`
3. При необходимости — инструкции по установке зависимостей в `check_deps()` (`lib/common.sh`)
