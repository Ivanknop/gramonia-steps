#!/usr/bin/env bash
# Arma el APK con el nombre del juego y deja solo los que sirven.
#
#   bash tool/build_apk.sh debug     -> apk/app-gramonia-steps-debug.apk
#   bash tool/build_apk.sh release   -> apk/app-gramonia-steps-<versión>-release.apk        (64 bits)
#                                       apk/app-gramonia-steps-<versión>-release-32bits.apk
#
# Flutter siempre los llama app-debug.apk y app-<abi>-release.apk, y deja una
# copia en build/app/outputs/apk/: acá se mueven y se borra lo demás.
# El release sale con --split-per-abi (le suma 2000 al código de versión del
# de 64 bits: sin eso Android no deja actualizar) y sin x86_64 (emuladores).
set -euo pipefail

cd "$(dirname "$0")/.."
mode="${1:-}"
name='app-gramonia-steps'
out='apk'
flutter_out='build/app/outputs/flutter-apk'

case "$mode" in
  debug)
    flutter build apk --debug
    mkdir -p "$out"
    mv "$flutter_out/app-debug.apk" "$out/$name-debug.apk"
    ;;
  release)
    version="$(sed -n 's/^version: *\([^+]*\).*/\1/p' pubspec.yaml)"
    flutter build apk --release --split-per-abi \
      --target-platform android-arm,android-arm64
    mkdir -p "$out"
    mv "$flutter_out/app-arm64-v8a-release.apk" "$out/$name-$version-release.apk"
    mv "$flutter_out/app-armeabi-v7a-release.apk" "$out/$name-$version-release-32bits.apk"
    ;;
  *)
    echo 'Uso: bash tool/build_apk.sh debug|release' >&2
    exit 1
    ;;
esac

# Las copias que deja Flutter (y los APK viejos) no hacen falta.
rm -f "$flutter_out"/*.apk "$flutter_out"/*.sha1
rm -rf build/app/outputs/apk
ls -lh "$out"
