#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
PACKAGE_ROOT="${SCRIPT_DIR:h}"
SOURCE_FILE="$PACKAGE_ROOT/Sources/GlassLoupe/GlassLoupe.swift"
OVERLAY_ROOT="$PACKAGE_ROOT/Generated/SwiftUIPackageOverlay"
SHIMS_ROOT="$PACKAGE_ROOT/Shims"
ARTIFACTS_ROOT="$PACKAGE_ROOT/Artifacts"
BUILD_ROOT="$(mktemp -d "$PACKAGE_ROOT/.build/xcframework.XXXXXX")"
MODULE_CACHE="$BUILD_ROOT/ModuleCache"
MODULE_NAME="GlassLoupe"

if [[ ! -f "$OVERLAY_ROOT/SwiftUICore.swiftmodule/arm64-apple-ios-simulator.package.swiftinterface" ]]; then
    print -u2 "error: SwiftUICore package overlay is missing."
    print -u2 "Run ./Scripts/prepare-overlay.sh first."
    exit 1
fi

DEVICE_SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
SIMULATOR_SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"

make_info_plist() {
    local framework="$1"
    local plist="$framework/Info.plist"

    plutil -create xml1 "$plist"
    plutil -insert CFBundleIdentifier -string "dev.glassloupe.GlassLoupe" "$plist"
    plutil -insert CFBundleName -string "$MODULE_NAME" "$plist"
    plutil -insert CFBundleExecutable -string "$MODULE_NAME" "$plist"
    plutil -insert CFBundlePackageType -string "FMWK" "$plist"
    plutil -insert CFBundleShortVersionString -string "1.0.0" "$plist"
    plutil -insert CFBundleVersion -string "1" "$plist"
    plutil -insert MinimumOSVersion -string "26.0" "$plist"
}

compile_framework() {
    local sdk="$1"
    local target="$2"
    local module_triple="$3"
    local output_root="$4"
    local framework="$output_root/$MODULE_NAME.framework"
    local module_dir="$framework/Modules/$MODULE_NAME.swiftmodule"
    local sdk_path

    if [[ "$sdk" == "iphoneos" ]]; then
        sdk_path="$DEVICE_SDK"
    else
        sdk_path="$SIMULATOR_SDK"
    fi

    mkdir -p "$module_dir" "$MODULE_CACHE"
    make_info_plist "$framework"

    xcrun --sdk "$sdk" swiftc "$SOURCE_FILE" \
        -parse-as-library \
        -emit-library \
        -emit-module \
        -enable-library-evolution \
        -swift-version 6 \
        -module-name "$MODULE_NAME" \
        -target "$target" \
        -sdk "$sdk_path" \
        -I "$OVERLAY_ROOT" \
        -I "$SHIMS_ROOT" \
        -package-name SwiftUI \
        -experimental-package-interface-load \
        -module-cache-path "$MODULE_CACHE" \
        -emit-module-path "$module_dir/$module_triple.swiftmodule" \
        -emit-module-interface-path "$module_dir/$module_triple.swiftinterface" \
        -emit-private-module-interface-path "$module_dir/$module_triple.private.swiftinterface" \
        -Xlinker -install_name \
        -Xlinker "@rpath/SwiftUI.framework/SwiftUI" \
        -o "$framework/$MODULE_NAME"

    xcrun install_name_tool \
        -id "@rpath/$MODULE_NAME.framework/$MODULE_NAME" \
        "$framework/$MODULE_NAME"
}

DEVICE_ROOT="$BUILD_ROOT/iphoneos"
SIM_ARM64_ROOT="$BUILD_ROOT/iphonesimulator-arm64"
SIM_X86_64_ROOT="$BUILD_ROOT/iphonesimulator-x86_64"
SIM_UNIVERSAL_ROOT="$BUILD_ROOT/iphonesimulator"

echo "Building iPhoneOS arm64 framework..."
compile_framework iphoneos arm64-apple-ios26.0 arm64-apple-ios "$DEVICE_ROOT"

echo "Building iOS Simulator arm64 framework..."
compile_framework iphonesimulator arm64-apple-ios26.0-simulator arm64-apple-ios-simulator "$SIM_ARM64_ROOT"

echo "Building iOS Simulator x86_64 framework..."
compile_framework iphonesimulator x86_64-apple-ios26.0-simulator x86_64-apple-ios-simulator "$SIM_X86_64_ROOT"

mkdir -p "$SIM_UNIVERSAL_ROOT"
cp -R "$SIM_ARM64_ROOT/$MODULE_NAME.framework" "$SIM_UNIVERSAL_ROOT/$MODULE_NAME.framework"
cp "$SIM_X86_64_ROOT/$MODULE_NAME.framework/Modules/$MODULE_NAME.swiftmodule/"x86_64-apple-ios-simulator.* \
    "$SIM_UNIVERSAL_ROOT/$MODULE_NAME.framework/Modules/$MODULE_NAME.swiftmodule/"
xcrun lipo -create \
    "$SIM_ARM64_ROOT/$MODULE_NAME.framework/$MODULE_NAME" \
    "$SIM_X86_64_ROOT/$MODULE_NAME.framework/$MODULE_NAME" \
    -output "$SIM_UNIVERSAL_ROOT/$MODULE_NAME.framework/$MODULE_NAME"

echo "Creating XCFramework..."
xcodebuild -create-xcframework \
    -framework "$DEVICE_ROOT/$MODULE_NAME.framework" \
    -framework "$SIM_UNIVERSAL_ROOT/$MODULE_NAME.framework" \
    -output "$BUILD_ROOT/$MODULE_NAME.xcframework"

mkdir -p "$ARTIFACTS_ROOT"
FINAL_ARTIFACT="$ARTIFACTS_ROOT/$MODULE_NAME.xcframework"

if [[ -e "$FINAL_ARTIFACT" ]]; then
    BACKUP_ARTIFACT="$ARTIFACTS_ROOT/$MODULE_NAME.xcframework.backup.$(date +%Y%m%d%H%M%S)"
    mv "$FINAL_ARTIFACT" "$BACKUP_ARTIFACT"
    echo "Previous artifact moved to: $BACKUP_ARTIFACT"
fi

mv "$BUILD_ROOT/$MODULE_NAME.xcframework" "$FINAL_ARTIFACT"

echo "XCFramework created at:"
echo "$FINAL_ARTIFACT"
