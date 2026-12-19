#!/usr/bin/env bash
# Compila Tradivel PDF (BentoPDF con la marca de Tradivel) para https://pdf.tradivel.com
#
# - Modo simple (sin la web promocional), español por defecto, logo de Tradivel.
# - Los módulos WASM (PyMuPDF, Ghostscript, CoherentPDF) y el OCR (Tesseract, español e inglés) se sirven desde el propio
#   servidor en /wasm/, sin depender de jsDelivr. Se descargan con scripts/prepare-airgap.sh (sin Docker).
#
# Uso: bash tradivel/build.sh   (Node 24; resultado en dist/, listo para copiar al servidor)
set -euo pipefail
cd "$(dirname "$0")/.."

SITE=https://pdf.tradivel.com
WASM_BASE_URL="$SITE/wasm"
OCR_LANGS=spa,eng
BUNDLE=tradivel/.bundle

export HUSKY=0
export SIMPLE_MODE=true
export DISABLE_GITHUB_STARS=true
export SITE_URL="$SITE"
export ALLOW_INDEXING=false
export VITE_DEFAULT_LANGUAGE=es
export VITE_BRAND_NAME="Tradivel PDF"
export VITE_BRAND_LOGO="images/tradivel/logo-primario-negativo.png"
export VITE_FOOTER_TEXT="© $(date +%Y) Tradivel. Uso interno."
export VITE_WASM_PYMUPDF_URL="$WASM_BASE_URL/pymupdf/"
export VITE_WASM_GS_URL="$WASM_BASE_URL/gs/"
export VITE_WASM_CPDF_URL="$WASM_BASE_URL/cpdf/"
export VITE_TESSERACT_WORKER_URL="$WASM_BASE_URL/ocr/worker.min.js"
export VITE_TESSERACT_CORE_URL="$WASM_BASE_URL/ocr/core"
export VITE_TESSERACT_LANG_URL="$WASM_BASE_URL/ocr/lang-data"
export VITE_TESSERACT_AVAILABLE_LANGUAGES="$OCR_LANGS"
export VITE_OCR_FONT_BASE_URL="$WASM_BASE_URL/ocr/fonts"
export NODE_OPTIONS="--max-old-space-size=3072"

# 1. Descargar los módulos WASM y del OCR (paquetes .tgz)
if [ ! -d "$BUNDLE" ] || [ "${REFRESCAR_WASM:-0}" = 1 ]; then
  rm -rf "$BUNDLE"
  bash scripts/prepare-airgap.sh --wasm-base-url "$WASM_BASE_URL" --skip-docker --output-dir "$BUNDLE" \
    --ocr-languages "$OCR_LANGS" --simple-mode --language es </dev/null
fi

# 2. Compilar
npm run build

# 3. Desempaquetar los WASM dentro de dist/wasm (misma estructura que setup.sh del paquete air-gap)
W=dist/wasm
rm -rf "$W"; mkdir -p "$W/pymupdf" "$W/gs" "$W/cpdf" "$W/ocr/core" "$W/ocr/lang-data" "$W/ocr/fonts"
T=$(mktemp -d)
tar xzf "$BUNDLE"/bentopdf-pymupdf-wasm-*.tgz -C "$W/pymupdf" --strip-components=1
mkdir "$T/gs" && tar xzf "$BUNDLE"/bentopdf-gs-wasm-*.tgz -C "$T/gs"
if [ -d "$T/gs/package/assets" ]; then cp -r "$T/gs/package/assets/"* "$W/gs/"; else cp -r "$T/gs/package/"* "$W/gs/"; fi
mkdir "$T/cpdf" && tar xzf "$BUNDLE"/coherentpdf-*.tgz -C "$T/cpdf"
if [ -d "$T/cpdf/package/dist" ]; then cp -r "$T/cpdf/package/dist/"* "$W/cpdf/"; else cp -r "$T/cpdf/package/"* "$W/cpdf/"; fi
mkdir "$T/tess" && tar xzf "$(ls "$BUNDLE"/tesseract.js-[0-9]*.tgz | head -1)" -C "$T/tess"
cp "$T/tess/package/dist/worker.min.js" "$W/ocr/worker.min.js"
tar xzf "$BUNDLE"/tesseract.js-core-*.tgz -C "$W/ocr/core" --strip-components=1
cp "$BUNDLE"/tesseract-langdata/*.traineddata.gz "$W/ocr/lang-data/"
cp "$BUNDLE"/ocr-fonts/* "$W/ocr/fonts/"
rm -rf "$T"

echo "Listo: dist/ ($(du -sh dist | cut -f1)). Desplegar con tradivel/desplegar.sh"
