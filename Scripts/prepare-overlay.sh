#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
PACKAGE_ROOT="${SCRIPT_DIR:h}"
OVERLAY_ROOT="$PACKAGE_ROOT/Generated/SwiftUIPackageOverlay"

mkdir -p "$OVERLAY_ROOT"

for SDK_NAME in iphoneos iphonesimulator; do
    SDK_PATH="$(xcrun --sdk "$SDK_NAME" --show-sdk-path)"

    for MODULE_NAME in SwiftUI SwiftUICore; do
        SOURCE_DIR="$SDK_PATH/System/Library/Frameworks/$MODULE_NAME.framework/Modules/$MODULE_NAME.swiftmodule"
        DESTINATION_DIR="$OVERLAY_ROOT/$MODULE_NAME.swiftmodule"

        mkdir -p "$DESTINATION_DIR"

        for INTERFACE in "$SOURCE_DIR"/*.swiftinterface; do
            [[ -f "$INTERFACE" ]] || continue

            BASENAME="${INTERFACE:t}"
            STEM="${BASENAME%.swiftinterface}"
            cp "$INTERFACE" "$DESTINATION_DIR/$BASENAME"
            cp "$INTERFACE" "$DESTINATION_DIR/$STEM.package.swiftinterface"
        done
    done
done

mkdir -p "$PACKAGE_ROOT/.build/PatchOverlayModuleCache"
xcrun swift \
    -module-cache-path "$PACKAGE_ROOT/.build/PatchOverlayModuleCache" \
    "$SCRIPT_DIR/patch-overlay.swift" \
    "$OVERLAY_ROOT"

if [[ ! -d "$OVERLAY_ROOT/SwiftUI.swiftmodule" || ! -d "$OVERLAY_ROOT/SwiftUICore.swiftmodule" ]]; then
    print -u2 "error: SwiftUI interfaces were not found in the selected Xcode SDKs"
    exit 1
fi

echo "SwiftUI package-interface overlay created at:"
echo "$OVERLAY_ROOT"
