#!/bin/zsh
set -eu
cd "${0:A:h}/.."
staging=$(mktemp -d /private/tmp/luma-tests.XXXXXX)
xcrun swiftc -module-cache-path "$staging/module-cache" Source/DisplayPolicy.swift Tests/main.swift -o "$staging/policy-tests"
"$staging/policy-tests"
