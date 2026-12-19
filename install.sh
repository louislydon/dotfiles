#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="${SRC_DIR:-$REPO_DIR/.config/firefox/chrome}"

PREF_LINES=(
  'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
  'user_pref("browser.display.use_document_fonts", 0);'
  'user_pref("font.default.x-western", "monospace");'
  'user_pref("font.name.monospace.x-western", "Maple Mono NF");'
  'user_pref("font.name.sans-serif.x-western", "Maple Mono NF");'
  'user_pref("font.name.serif.x-western", "Maple Mono NF");'
)

PACMAN_PKGS=(
  base-devel
  kitty
  hyprland
  hyprshot
  hyprpaper
  helix
  matugen
  yazi
  firefox
  btop
  wiremix
  rust
  git
  starship
  rclone
  gnupg
  fuse3
  mesa
  vulkan-intel
  vulkan-icd-loader
  libglvnd
)

sudo pacman -Syu --needed "${PACMAN_PKGS[@]}"

if ! command -v yay >/dev/null 2>&1; then
  TMP_BUILD="$(mktemp -d)"
  git clone https://aur.archlinux.org/yay.git "$TMP_BUILD/yay"
  (
    cd "$TMP_BUILD/yay"
    makepkg -si --noconfirm
  )
  rm -rf "$TMP_BUILD"
fi

yay -S --needed --noconfirm python-pywalfox maplemono-nf mocktail

mkdir -p "$HOME/.config" "$HOME/.local" "$HOME/Pictures"

if [ -d "$REPO_DIR/.config" ]; then
  cp -rT "$REPO_DIR/.config" "$HOME/.config"
fi

rm -rf "$HOME/.config/firefox"

if [ -d "$REPO_DIR/.local" ]; then
  cp -rT "$REPO_DIR/.local" "$HOME/.local"
fi

if [ -d "$REPO_DIR/Pictures" ]; then
  cp -rT "$REPO_DIR/Pictures" "$HOME/Pictures"
fi

if [ -f "$REPO_DIR/.bashrc" ]; then
  cp -f "$REPO_DIR/.bashrc" "$HOME/.bashrc"
fi

if [ -d "$HOME/.local/bin" ]; then
  find "$HOME/.local/bin" -maxdepth 1 -type f -exec chmod +x {} +
fi

shopt -s nullglob
profiles=(
  "$HOME/.config/mozilla/firefox/"*.default-release
  "$HOME/.mozilla/firefox/"*.default-release
)

if [ "${#profiles[@]}" -eq 0 ]; then
  echo "No *.default-release Firefox profile found yet. Launch Firefox once, then re-run this script to apply user.js and chrome files."
else
  for profile in "${profiles[@]}"; do
    [ -d "$profile" ] || continue

    user_js="$profile/user.js"
    touch "$user_js"
    for pref in "${PREF_LINES[@]}"; do
      if ! grep -Fqx "$pref" "$user_js"; then
        printf '%s\n' "$pref" >> "$user_js"
      fi
    done

    chrome_dir="$profile/chrome"
    mkdir -p "$chrome_dir"
    if [ -d "$SRC_DIR" ]; then
      cp -rf "$SRC_DIR/." "$chrome_dir/"
    fi
  done
fi

RCLONE_ENCRYPTED="$REPO_DIR/.config/rclone/rclone.conf.gpg"
RCLONE_CONFIG="$HOME/.config/rclone/rclone.conf"

if [ -f "$RCLONE_ENCRYPTED" ]; then
  mkdir -p "$HOME/.config/rclone"
  TMP_GPG_DIR="$(mktemp -d)"

  if gpg --output "$TMP_GPG_DIR/rclone.conf" --decrypt "$RCLONE_ENCRYPTED"; then
    install -m 600 "$TMP_GPG_DIR/rclone.conf" "$RCLONE_CONFIG"
    echo "Installed rclone config to $RCLONE_CONFIG"
  else
    rm -rf "$TMP_GPG_DIR"
    echo "Could not decrypt rclone.conf.gpg; existing config was left untouched." >&2
    exit 1
  fi

  rm -rf "$TMP_GPG_DIR"
else
  echo "No rclone.conf.gpg found in $REPO_DIR; skipping config decryption."
fi

# Disable the systemd service from the previous version, if it exists.
if command -v systemctl >/dev/null 2>&1; then
  systemctl --user disable --now rclone-icloud-mount.service >/dev/null 2>&1 || true
fi

if [ -f "$RCLONE_CONFIG" ]; then
  mkdir -p "$HOME/Public"

  if pgrep -u "$(id -u)" -f '[r]clone mount.*icloud:' >/dev/null; then
    echo "An rclone iCloud mount is already running; leaving it alone."
  elif mountpoint -q "$HOME/Public"; then
    echo "$HOME/Public is already mounted; leaving it alone."
  else
    nohup rclone mount \
      --config="$RCLONE_CONFIG" \
      --vfs-cache-mode writes \
      icloud: "$HOME/Public" \
      >/dev/null 2>&1 </dev/null &

    echo "Started rclone iCloud mount at $HOME/Public."
  fi
else
  echo "No rclone config found; skipping the iCloud mount."
fi
