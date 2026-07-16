#!/bin/bash
# === ОБЩАЯ БИБЛИОТЕКА ===
# Подгружается скриптами main.sh и другими

set -e

# --- Логирование с меткой времени ---
log() { printf '[%s] %s\n' "$(date '+%H:%M:%S')" "$*"; }

# --- Определение ОС и платформенных дефолтов ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/platform/detect.sh"
detect_platform

# CMYK_PROFILE: если не задан — берём платформенный дефолт
if [ -z "${CMYK_PROFILE:-}" ]; then
    if [ -n "${DEFAULT_CMYK_PROFILE:-}" ] && [ -f "$DEFAULT_CMYK_PROFILE" ]; then
        CMYK_PROFILE="$DEFAULT_CMYK_PROFILE"
    else
        log "⚠️  CMYK-профиль не найден, конвертация без профиля (базовая)"
        log "   Для точной цветопередачи укажите профиль через --cmyk-profile"
        CMYK_PROFILE=""
    fi
fi

# --- Проверка зависимостей ---
check_deps() {
    local missing=()

    if ! command -v magick &>/dev/null; then
        missing+=("ImageMagick (magick)")
    fi
    if ! command -v awk &>/dev/null; then
        missing+=("awk")
    fi

    # Ghostscript нужен ImageMagick для чтения PDF
    local gs_cmd
    case "$PLATFORM" in
        windows) gs_cmd="gswin64c" ;;
        *)       gs_cmd="gs" ;;
    esac
    if ! command -v "$gs_cmd" &>/dev/null; then
        missing+=("Ghostscript ($gs_cmd)")
    fi

    if [ ${#missing[@]} -gt 0 ]; then
        log "❌ Не хватает зависимостей: ${missing[*]}"
        log ""
        case "$PLATFORM" in
            darwin)
                log "   Установите через Homebrew:"
                log "   brew install imagemagick ghostscript"
                ;;
            windows)
                log "   Скачайте и установите:"
                log "   • ImageMagick: https://imagemagick.org/script/download.php#windows"
                log "     При установке отметьте «Install legacy utilities» и «Add to PATH»."
                log "   • Ghostscript: https://ghostscript.com/releases/gsdnld.html"
                log "     Выберите «Ghostscript AGPL Release» для Windows (64-bit)."
                log "     При установке отметьте «Add to PATH»."
                log "   Перезапустите Git Bash после установки."
                ;;
        esac
        exit 1
    fi
}
check_deps

# --- Функция: см → пиксели (используем awk — работает на всех платформах) ---
cm_to_px() {
    # $1 = см, $2 = DPI
    awk "BEGIN { printf \"%.0f\", ($1 * $2) / 2.54 }"
}

# --- Функция: PDF → CMYK TIFF ---
pdf_to_cmyk_tiff() {
    local pdf="$1"
    local tiff="$2"
    local width_px="$3"
    local height_px="$4"

    local supersample_dpi=$((DPI * 2))

    # Аргументы профиля: если задан — добавляем, иначе базовая CMYK-конвертация
    local profile_args=()
    if [ -n "${CMYK_PROFILE:-}" ]; then
        profile_args=(-profile "$CMYK_PROFILE")
    fi

    log "→ Растеризуем ${width_px}×${height_px} px (${DPI} DPI, суперсэмплинг ${supersample_dpi} DPI)..."

    if [ "${VERBOSE:-0}" = "1" ]; then
        # --- Verbose: запускаем magick с -monitor, выводим всё как есть ---
        magick \
            -monitor \
            -density "$supersample_dpi" \
            "$pdf" \
            -resample "$DPI" \
            -resize "${width_px}x${height_px}!" \
            -filter Lanczos \
            -background white \
            -flatten \
            -alpha off \
            -colorspace CMYK \
            "${profile_args[@]}" \
            -depth 8 \
            -compress LZW \
            -units PixelsPerInch \
            -density "$DPI" \
            "$tiff"
    else
        # --- Обычный режим: спиннер + таймер ---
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
            "${profile_args[@]}" \
            -depth 8 \
            -compress LZW \
            -units PixelsPerInch \
            -density "$DPI" \
            "$tiff" &

        local magick_pid=$!
        _spinner "$magick_pid"
        local exit_code=$?

        if [ $exit_code -ne 0 ]; then
            log "❌ Ошибка при растеризации (код $exit_code)"
            exit 1
        fi
    fi

    local filesize
    filesize=$(du -h "$tiff" | cut -f1)
    log "✓ Готово: $tiff ($filesize)"
}

# --- Анимированный спиннер с таймером ---
# Запускается пока указанный PID жив.
# Использование: long_running_command & _spinner $!
_spinner() {
    local pid=$1
    local delay=0.1
    local spinstr='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
    local start_time
    start_time=$(date +%s)
    local i=0

    while kill -0 "$pid" 2>/dev/null; do
        local elapsed
        elapsed=$(( $(date +%s) - start_time ))
        local char="${spinstr:$i:1}"
        printf "\r  %s  (прошло %dс)  " "$char" "$elapsed"
        i=$(( (i + 1) % ${#spinstr} ))
        sleep "$delay"
    done
    # Зачищаем строку спиннера пробелами
    printf "\r%*s\r" 60 ""
    wait "$pid"
    return $?
}

# --- Функция: создание sRGB-превью для просмотра на macOS ---
generate_preview() {
    local tiff="$1"
    local basename="${tiff##*/}"
    local preview="${OUTPUT_DIR}/jpg/${basename%.tiff}.jpg"

    log "→ Создаём превью (sRGB JPEG)..."
    magick "$tiff" \
        -colorspace sRGB \
        -resize 1920x \
        -quality 85 \
        "$preview"
    log "✓ Превью: $preview"
}

# --- Функция: обработка одного PDF ---
# Аргументы: width_cm height_cm pdf_path
process_frame() {
    local width_cm="$1"
    local height_cm="$2"
    local pdf_file="$3"

    local pdf_basename
    pdf_basename="$(basename "$pdf_file" .pdf)"

    local w_px
    local h_px
    w_px=$(cm_to_px "$width_cm" "$DPI")
    h_px=$(cm_to_px "$height_cm" "$DPI")
    log "  Размер: ${w_px}×${h_px} px (~$(( w_px * h_px / 1000000 )) Мп)"

    if [ ! -f "$pdf_file" ]; then
        log "❌ PDF не найден: $pdf_file"
        exit 1
    fi

    mkdir -p "$OUTPUT_DIR"/{tiff,jpg}

    local tiff_file="${OUTPUT_DIR}/tiff/${pdf_basename}.tiff"

    pdf_to_cmyk_tiff "$pdf_file" "$tiff_file" "$w_px" "$h_px"
    generate_preview "$tiff_file"
}
