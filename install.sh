#!/usr/bin/env bash
set -euo pipefail

THEME_NAME="sddm-stupid-theme"
THEME_DIR="/usr/share/sddm/themes/${THEME_NAME}"
SDDM_CONF_DIR="/etc/sddm.conf.d"
SDDM_CONF_FILE="${SDDM_CONF_DIR}/zz-${THEME_NAME}.conf"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ORIG_ARGS=("$@")

COPY_ONLY=false
UNINSTALL=false

usage() {
  cat <<EOF
Usage: sudo ./install.sh [OPTIONS]

Install and activate the '${THEME_NAME}' SDDM theme.

Options:
  --copy-only   Install theme files to ${THEME_DIR} without modifying SDDM config
  --uninstall   Remove installed theme files and ${SDDM_CONF_FILE}
  -h, --help    Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --copy-only)
      COPY_ONLY=true
      shift
      ;;
    --uninstall)
      UNINSTALL=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

require_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    echo "Error: Root privileges are required. Please run with sudo:" >&2
    if [[ ${#ORIG_ARGS[@]} -gt 0 ]]; then
      echo "  sudo $0 ${ORIG_ARGS[*]}" >&2
    else
      echo "  sudo $0" >&2
    fi
    exit 1
  fi
}

if [[ "${UNINSTALL}" == true ]]; then
  require_root
  echo "Removing ${THEME_NAME} theme..."
  rm -rf "${THEME_DIR}"
  rm -f "${SDDM_CONF_FILE}"
  echo "Done. Removed ${THEME_DIR} and ${SDDM_CONF_FILE}."
  exit 0
fi

# Verify required theme files exist
REQUIRED_ITEMS=(
  "Main.qml"
  "metadata.desktop"
  "theme.conf"
  "Components"
  "assets"
)

for item in "${REQUIRED_ITEMS[@]}"; do
  if [[ ! -e "${SCRIPT_DIR}/${item}" ]]; then
    echo "Error: Missing required theme file/directory '${item}' in ${SCRIPT_DIR}" >&2
    exit 1
  fi
done

require_root

if ! command -v sddm-greeter-qt6 >/dev/null 2>&1; then
  echo "Warning: 'sddm-greeter-qt6' not found in PATH. This theme targets SDDM Qt 6 (QtVersion=6)." >&2
fi

echo "Installing '${THEME_NAME}' to ${THEME_DIR}..."
rm -rf "${THEME_DIR}"
mkdir -p "${THEME_DIR}"

cp -r "${SCRIPT_DIR}/Main.qml" \
      "${SCRIPT_DIR}/metadata.desktop" \
      "${SCRIPT_DIR}/theme.conf" \
      "${SCRIPT_DIR}/Components" \
      "${SCRIPT_DIR}/assets" \
      "${THEME_DIR}/"

# Ensure readable permissions for the sddm greeter user
chown -R root:root "${THEME_DIR}"
find "${THEME_DIR}" -type d -exec chmod 755 {} +
find "${THEME_DIR}" -type f -exec chmod 644 {} +

if [[ "${COPY_ONLY}" == false ]]; then
  echo "Configuring SDDM in ${SDDM_CONF_FILE}..."
  mkdir -p "${SDDM_CONF_DIR}"
  cat > "${SDDM_CONF_FILE}" <<EOF
[Theme]
Current=${THEME_NAME}
EOF
  chmod 644 "${SDDM_CONF_FILE}"
fi

echo ""
echo "Installation complete!"
echo "  Theme directory : ${THEME_DIR}"
if [[ "${COPY_ONLY}" == false ]]; then
  echo "  SDDM config     : ${SDDM_CONF_FILE}"
else
  echo "  SDDM config     : skipped (--copy-only)"
fi
echo ""
echo "Preview without restarting SDDM:"
echo "  sddm-greeter-qt6 --test-mode --theme ${THEME_DIR}"
echo ""
echo "Note: Changes will take effect on next reboot/logout (do not restart SDDM inside an active session)."
