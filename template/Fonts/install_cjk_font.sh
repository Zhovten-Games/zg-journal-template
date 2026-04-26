#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_URL="https://github.com/notofonts/noto-cjk/raw/main/Sans/OTF"

download_file() {
  local target_file="$1"
  local source_url="$2"

  if command -v curl >/dev/null 2>&1; then
    curl --fail --location --output "${target_file}" "${source_url}"
  elif command -v wget >/dev/null 2>&1; then
    wget --output-document="${target_file}" "${source_url}"
  else
    echo "Error: curl or wget is required to download ${source_url}" >&2
    exit 1
  fi
}

install_font() {
  local font_name="$1"
  local subdir="$2"
  local source_url="${BASE_URL}/${subdir}/${font_name}"

  echo "Downloading ${font_name}..."
  download_file "${SCRIPT_DIR}/${font_name}" "${source_url}"
  echo "Installed: ${SCRIPT_DIR}/${font_name}"
}

MODE="${1:-jp}"

echo "Installing Noto Sans CJK fonts into template/Fonts..."

case "${MODE}" in
  jp)
    install_font "NotoSansCJKjp-Regular.otf" "Japanese"
    ;;
  sc)
    install_font "NotoSansCJKsc-Regular.otf" "SimplifiedChinese"
    ;;
  tc)
    install_font "NotoSansCJKtc-Regular.otf" "TraditionalChinese"
    ;;
  kr)
    install_font "NotoSansCJKkr-Regular.otf" "Korean"
    ;;
  all)
    install_font "NotoSansCJKjp-Regular.otf" "Japanese"
    install_font "NotoSansCJKsc-Regular.otf" "SimplifiedChinese"
    install_font "NotoSansCJKtc-Regular.otf" "TraditionalChinese"
    install_font "NotoSansCJKkr-Regular.otf" "Korean"
    ;;
  *)
    echo "Usage: $0 [jp|sc|tc|kr|all]" >&2
    exit 1
    ;;
esac

echo "Done."
