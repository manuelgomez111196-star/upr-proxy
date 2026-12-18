#!/usr/bin/env bash
# build.sh — Compila UPR Proxy desde CachyOS/Arch.
#
# Uso: bash scripts/build.sh [debug|release] (por defecto: release).
# Con proxy: exporta las variables del shell y ejecuta igual.
# Las credenciales NO van aquí, van en tu ~/.bashrc.

set -e
cd "$(dirname "$0")/.."

VARIANT="${1:-release}"

case "$VARIANT" in
    debug)
        TASK=assembleDebug
        APK="app/build/outputs/apk/debug/app-debug.apk"
        ;;
    release)
        TASK=assembleRelease
        # app/build.gradle solo configura la firma si existe keystore.properties.
        if [ -f keystore.properties ]; then
            APK="app/build/outputs/apk/release/app-release.apk"
        else
            APK="app/build/outputs/apk/release/app-release-unsigned.apk"
        fi
        ;;
    *)
        echo "Uso: bash scripts/build.sh [debug|release]" >&2
        exit 2
        ;;
esac

echo "══════════════════════════════════════════"
echo "  UPR Proxy — compilando: $VARIANT"
echo "══════════════════════════════════════════"
echo ""

./gradlew "$TASK" --no-daemon --console=plain

echo ""
if [ -f "$APK" ]; then
    SIZE=$(du -h "$APK" | cut -f1)
    echo "══════════════════════════════════════════"
    echo "  ✅ BUILD SUCCESSFUL"
    echo "  📦 APK: $APK ($SIZE)"
    echo "══════════════════════════════════════════"
else
    echo "❌ No se encontró el APK esperado en $APK" >&2
    exit 1
fi
