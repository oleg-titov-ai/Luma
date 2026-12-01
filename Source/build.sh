#!/bin/zsh
set -eu
exec "${0:A:h}/../scripts/build.sh" "$@"
