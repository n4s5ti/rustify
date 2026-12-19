#!/bin/sh
set -eu
: "${RUST_ANYTHING_BIN:?Set RUST_ANYTHING_BIN to the tested local CLI}"
: "${APPIMAGETOOL:=appimagetool}"
case "$(head -c 4 "$RUST_ANYTHING_BIN")" in
*ELF) ;;
*) echo "RUST_ANYTHING_BIN must be the native binary, not the npm launcher script" >&2; exit 1 ;;
esac
arch="$(uname -m)"
out="${1:-$PWD/target/Rustify-0.3.0-$arch.AppImage}"
if test -e "$out"; then echo "Choose an unused .AppImage path" >&2; exit 1; fi
cargo build --release --locked
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
app="$work/Rustify.AppDir"
lic="$app/usr/share/licenses/rustify"
mkdir -p "$app/usr/bin" "$lic"
cp "${CARGO_TARGET_DIR:-target}/release/rustify-ra" "$app/usr/bin/"
cp "$RUST_ANYTHING_BIN" "$app/usr/bin/rust-anything"
cp assets/icon-256.png "$app/rustify.png"
cp LICENSE RUST-ANYTHING-LICENSE.txt assets/fonts/OFL-*.txt "$lic/"
cp assets/tools/LICENSE.txt "$lic/LobeHub-LICENSE.txt"
cat >"$app/rustify.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Rustify
Comment=Port a function, CLI or HTTP server to Rust
Exec=rustify-ra
Icon=rustify
StartupWMClass=rustify
Categories=Development;
Terminal=false
DESKTOP
ln -s usr/bin/rustify-ra "$app/AppRun"
ARCH="$arch" "$APPIMAGETOOL" --no-appstream "$app" "$out"
