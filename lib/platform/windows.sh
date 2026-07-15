#!/bin/bash
# === Windows Platform Defaults (Git Bash / MSYS2) ===

# Типовые пути к CMYK ICC-профилям в Windows
# Адобы ставят профили сюда; системные — в spool/drivers/color
_WIN_CANDIDATES=(
    "/c/Windows/System32/spool/drivers/color"
    "/c/Program Files/Adobe/Adobe Photoshop/Color/Profiles/Recommended"
    "/c/Program Files/Adobe/Adobe Photoshop/Presets/Color/CMYK"
)

_find_cmyk_profile() {
    for dir in "${_WIN_CANDIDATES[@]}"; do
        if [ -d "$dir" ]; then
            # Ищем первый попавшийся .icc/.icm с упоминанием CMYK или Coated
            local found
            found=$(find "$dir" -maxdepth 1 -iname "*cmyk*" -o -iname "*coated*" 2>/dev/null | head -1)
            if [ -n "$found" ]; then
                echo "$found"
                return 0
            fi
        fi
    done
    return 1
}

DEFAULT_CMYK_PROFILE="$(_find_cmyk_profile || true)"

if [ -z "$DEFAULT_CMYK_PROFILE" ]; then
    log "⚠️  CMYK-профиль не найден автоматически."
    log "   Укажите CMYK_PROFILE в config/settings.sh вручную."
    log "   Пример пути: /c/Windows/System32/spool/drivers/color/USWebCoatedSWOP.icc"
fi
