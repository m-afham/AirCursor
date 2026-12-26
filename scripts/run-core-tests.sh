#!/bin/zsh
# Runs the AirCursorCore tests without Xcode: compiles the core and its tests into one binary
# with a small XCTest shim. With Xcode installed, `swift test` is the normal way.
set -euo pipefail
cd -- "${0:A:h}/.."
out="$(mktemp -d)"; trap 'rm -rf "$out"' EXIT
mkdir -p "$out/tests"
for f in Tests/AirCursorCoreTests/*.swift; do
  { echo "import Foundation"; grep -vE '^(import XCTest|@testable import AirCursorCore)$' "$f"; } > "$out/tests/${f:t}"
done
python3 -I scripts/testshim/gen-main.py "$out"/tests/*.swift > "$out/main.swift"
xcrun swiftc -swift-version 5 -sdk "${SDKROOT:-$(xcrun --show-sdk-path)}" -parse-as-library \
  Sources/AirCursorCore/*.swift "$out"/tests/*.swift scripts/testshim/XCTestShim.swift "$out/main.swift" -o "$out/core-tests"
"$out/core-tests"
