#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "flutter is required and must be on PATH" >&2
  exit 1
fi
if ! command -v appimagetool >/dev/null 2>&1; then
  echo "appimagetool is required (on Arch, install appimagetool-bin from AUR)" >&2
  exit 1
fi

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$project_root"

flutter build linux --release

bundle_dir="$(find build/linux -type d -path '*/release/bundle' -print -quit)"
if [[ -z "$bundle_dir" ]]; then
  echo "Flutter Linux release bundle was not found" >&2
  exit 1
fi

architecture="$(uname -m)"
appimage_root="build/appimage"
appdir="$appimage_root/AppDir"
rm -rf "$appdir"
mkdir -p "$appdir/usr/bin"
cp -a "$bundle_dir/." "$appdir/usr/bin/"
cp android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png \
  "$appdir/wordle_drawer.png"

cat > "$appdir/AppRun" <<'EOF'
#!/bin/sh
appdir="$(dirname "$(readlink -f "$0")")"
exec "$appdir/usr/bin/wordle_drawer" "$@"
EOF
chmod +x "$appdir/AppRun"

cat > "$appdir/wordle_drawer.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Wordle Drawer
Exec=wordle_drawer
Icon=wordle_drawer
Categories=Game;Utility;
Terminal=false
EOF

mkdir -p "$appimage_root"
ARCH="$architecture" appimagetool \
  "$appdir" "$appimage_root/Wordle_Drawer-$architecture.AppImage"
