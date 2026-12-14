#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target="${1:-x86_64-unknown-linux-gnu}"
destination="$root/plugins"

case "$target" in
  x86_64-unknown-linux-gnu) platform="linux" ;;
  x86_64-pc-windows-gnu) platform="windows" ;;
  x86_64-pc-windows-msvc) platform="windows" ;;
  *)
    printf 'Unsupported target: %s\n' "$target" >&2
    exit 2
    ;;
esac

export CARGO_HOME="$root/.cargo-home"
rm -rf "$root/target/bundled/StereoDelay.vst3" "$root/target/bundled/StereoDelay.clap"
if [ "$target" = x86_64-pc-windows-msvc ]; then
  # Cross-build from Linux/WSL with cargo-xwin; the bundle layout matches `cargo xtask bundle`.
  export XWIN_ACCEPT_LICENSE=1
  RUSTFLAGS="${RUSTFLAGS:-} -C target-feature=+crt-static" \
    cargo xwin build --release --lib --target "$target"
  dll="$root/target/$target/release/stereo_delay.dll"
  mkdir -p "$root/target/bundled/StereoDelay.vst3/Contents/x86_64-win"
  cp "$dll" "$root/target/bundled/StereoDelay.vst3/Contents/x86_64-win/StereoDelay.vst3"
  cp "$dll" "$root/target/bundled/StereoDelay.clap"
else
  cargo xtask bundle stereo-delay --release --target "$target"
fi

mkdir -p "$destination/$platform"
rm -rf "$destination/$platform/StereoDelay.vst3"
rm -f "$destination/$platform/StereoDelay.clap"
cp -a "$root/target/bundled/StereoDelay.vst3" "$destination/$platform/"
cp -a "$root/target/bundled/StereoDelay.clap" "$destination/$platform/"

printf 'Created VST3 and CLAP packages in %s/%s\n' "$destination" "$platform"
