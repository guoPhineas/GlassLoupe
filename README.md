# GlassLoupe

GlassLoupe is a minimal research project that exposes SwiftUI's private
`_Glass.loupe` preset through a small public view extension. The included iOS
demo places the effect in a draggable circular lens over a background image.

```swift
import GlassLoupe
import SwiftUI

Color.clear
    .frame(width: 148, height: 148)
    .glassLoupe(in: Circle())
```

## Warning

> [!Warning]
>
> This project uses private SwiftUI implementation details. `_Glass` and `_glassEffect` are not public API, may change without notice, and must be revalidated for every OS and Xcode release. Applications using these symbols may be rejected by App Review. 
>
> **Use this project only for research, experiments, and local prototypes.**

## Requirements

- Xcode 26 or later
- iOS 26 or later
- macOS with the iOS device and simulator SDKs installed

The checked-in XCFramework contains arm64 device code plus arm64 and x86_64
simulator code.

## How to use

### Build the XCFramework

The public Swift SDK does not declare `_Glass.loupe`. The build scripts create
a temporary package-interface overlay that adds only the two declarations this
project needs, then compile a distributable binary framework.

```sh
./Scripts/prepare-overlay.sh
./Scripts/build-xcframework.sh
```

The resulting binary is written to
`Artifacts/GlassLoupe.xcframework`. Generated SDK overlays and intermediate
build files are ignored by Git.

### Run the demo

1. Clone the repository.
2. Open `Demo/GlassLoupeDemo.xcodeproj` in Xcode.
3. Select an iOS 26 simulator or device.
4. Build and run the `GlassLoupeDemo` scheme.
5. Drag the circular lens across the background image.

The demo keeps all drag state inside `ContentView`, clamps the lens to the
visible canvas, and uses `Assets.xcassets/Background.imageset` as its background
image.

## Add GlassLoupe to another project

Add this repository as a local or remote Swift package and link the
`GlassLoupe` product to your iOS target. Then import `GlassLoupe` and apply
`glassLoupe(in:)` to a clear view with an explicit size. Content placed behind
that view becomes the loupe input.

```swift
struct Loupe: View {
    var body: some View {
        Color.clear
            .frame(width: 160, height: 160)
            .glassLoupe(in: Circle())
    }
}
```

The shape is generic, so rounded rectangles and custom SwiftUI shapes are also
supported:

```swift
Color.clear
    .frame(width: 280, height: 140)
    .glassLoupe(in: RoundedRectangle(cornerRadius: 28, style: .continuous))
```

## Repository layout

```text
GlassLoupe/
├── Artifacts/GlassLoupe.xcframework
├── Demo/
│   ├── GlassLoupeDemo.xcodeproj
│   └── GlassLoupeDemo/
├── Scripts/
├── Sources/GlassLoupe/GlassLoupe.swift
├── Package.swift
└── README.md
```

## License

This project is available under the MIT License. Apple's frameworks and private
APIs are not part of this license.
