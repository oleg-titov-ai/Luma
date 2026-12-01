#!/bin/zsh
set -eu
cd "${0:A:h}/.."
staging=$(mktemp -d /private/tmp/luma-build.XXXXXX)
mkdir -p "$staging/Luma.app/Contents/MacOS" "$staging/Luma.app/Contents/Resources" "$staging/module-cache"
cp Info.plist "$staging/Luma.app/Contents/Info.plist"
if [[ -f docs/assets/Luma.icns ]]; then
    cp docs/assets/Luma.icns "$staging/Luma.app/Contents/Resources/Luma.icns"
fi
cp docs/assets/donate-tron.png "$staging/Luma.app/Contents/Resources/donate-tron.png"
for architecture in arm64 x86_64; do
    xcrun swiftc -O -module-cache-path "$staging/module-cache" -target "$architecture-apple-macosx13.0" -framework AppKit -framework MetalKit -framework ServiceManagement Source/main.swift Source/Localization.swift Source/DisplayPolicy.swift -o "$staging/Luma-$architecture"
done
xcrun lipo -create "$staging/Luma-arm64" "$staging/Luma-x86_64" -output "$staging/Luma.app/Contents/MacOS/Luma"
codesign --force --sign - "$staging/Luma.app"
codesign --verify --strict "$staging/Luma.app"
ditto --norsrc "$staging/Luma.app" Luma.app
ditto -c -k --keepParent --norsrc "$staging/Luma.app" Luma.zip
printf 'Готово: %s/Luma.app\n' "$PWD"
