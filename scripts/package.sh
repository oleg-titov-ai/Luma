#!/bin/zsh
set -eu
cd "${0:A:h}/.."
app_path="${1:-$PWD/Luma.app}"
archive_path="${2:-$PWD/Luma.zip}"
staging=$(mktemp -d /private/tmp/luma-package.XXXXXX)
trap 'rm -rf -- "$staging"' EXIT
mkdir -p "$staging/package"
ditto --norsrc "$app_path" "$staging/package/Luma.app"
codesign --verify --strict "$staging/package/Luma.app"
for language in RU EN DE ES; do
    cp "docs/install/INSTALL-$language.txt" "$staging/package/INSTALL-$language.txt"
done
ditto -c -k --norsrc "$staging/package" "$archive_path"
cd "${archive_path:h}"
shasum -a 256 "${archive_path:t}" > SHA256SUMS.txt
