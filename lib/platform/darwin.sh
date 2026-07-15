#!/bin/bash
# === macOS Platform Defaults ===

DEFAULT_CMYK_PROFILE="/System/Library/ColorSync/Profiles/Generic CMYK Profile.icc"

# Проверяем существование дефолтного профиля
if [ ! -f "$DEFAULT_CMYK_PROFILE" ]; then
    log "⚠️  Стандартный CMYK-профиль не найден: $DEFAULT_CMYK_PROFILE"
    log "   Укажите CMYK_PROFILE в config/settings.sh вручную."
    DEFAULT_CMYK_PROFILE=""
fi
