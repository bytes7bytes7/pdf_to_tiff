#!/bin/bash
# === macOS Platform Defaults ===

DEFAULT_CMYK_PROFILE="/System/Library/ColorSync/Profiles/Generic CMYK Profile.icc"

# Проверяем существование дефолтного профиля
if [ ! -f "$DEFAULT_CMYK_PROFILE" ]; then
    DEFAULT_CMYK_PROFILE=""
fi
