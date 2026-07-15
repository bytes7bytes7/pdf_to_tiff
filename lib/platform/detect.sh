#!/bin/bash
# === OS Detection & Platform Initialization ===
# Определяет $PLATFORM и загружает платформо-зависимые настройки.
#
# $PLATFORM принимает одно из значений: darwin | windows
# После загрузки доступны:
#   $PLATFORM              — имя платформы
#   $DEFAULT_CMYK_PROFILE  — путь к CMYK ICC-профилю по умолчанию для данной ОС

detect_platform() {
    local os
    os="$(uname -s)"

    case "$os" in
        Darwin)  PLATFORM="darwin" ;;
        MINGW*|MSYS*|CYGWIN*)  PLATFORM="windows" ;;
        *)
            log "❌ Неподдерживаемая ОС: $os"
            log "   Скрипт работает только на macOS и Windows (Git Bash)."
            exit 1
            ;;
    esac

    log "→ Платформа: $PLATFORM ($os)"

    # Загружаем платформо-зависимые дефолты
    local platform_file="${SCRIPT_DIR}/platform/${PLATFORM}.sh"
    if [ -f "$platform_file" ]; then
        source "$platform_file"
    else
        log "⚠️  Файл платформы не найден: $platform_file"
        log "   Некоторые настройки могут быть недоступны."
    fi
}
