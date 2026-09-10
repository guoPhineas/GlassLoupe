import SwiftUI

/// Research-only access to SwiftUI's private loupe glass preset.
///
/// `_Glass.loupe` is an implementation detail and may change or disappear in
/// any OS release. Do not ship this API in an App Store application.
@available(iOS 26.0, *)
public extension View {
    /// Applies SwiftUI's private system loupe glass preset in `shape`.
    ///
    /// The effect samples, refracts, and magnifies content rendered behind the
    /// receiving view using SwiftUI's compositor-backed glass pipeline.
    nonisolated func glassLoupe<S: Shape>(in shape: S) -> some View {
        _glassEffect(.loupe, in: shape)
    }
    nonisolated func glassMenu<S: Shape>(in shape: S) -> some View {
        _glassEffect(.menu, in: shape)
    }
    nonisolated func glassDock<S: Shape>(in shape: S) -> some View {
        _glassEffect(.dock, in: shape)
    }
    nonisolated func glassAppIcons<S: Shape>(in shape: S) -> some View {
        _glassEffect(.appIcons, in: shape)
    }
    nonisolated func glassWidgets<S: Shape>(in shape: S) -> some View {
        _glassEffect(.widgets, in: shape)
    }
    nonisolated func glassFacetime<S: Shape>(in shape: S) -> some View {
        _glassEffect(.facetime, in: shape)
    }
    nonisolated func glassControlCenter<S: Shape>(in shape: S) -> some View {
        _glassEffect(.controlCenter, in: shape)
    }
    nonisolated func glassSiri<S: Shape>(in shape: S) -> some View {
        _glassEffect(.siri, in: shape)
    }
    nonisolated func glassFocusBorder<S: Shape>(in shape: S) -> some View {
        _glassEffect(.focusBorder, in: shape)
    }
    nonisolated func glassKeyboard<S: Shape>(in shape: S) -> some View {
        _glassEffect(.keyboard, in: shape)
    }
    nonisolated func glassSidebar<S: Shape>(in shape: S) -> some View {
        _glassEffect(.sidebar, in: shape)
    }
    nonisolated func glassControl<S: Shape>(in shape: S) -> some View {
        _glassEffect(.control, in: shape)
    }
    nonisolated func glassCamera<S: Shape>(in shape: S) -> some View {
        _glassEffect(.camera, in: shape)
    }
    nonisolated func glassMonogram<S: Shape>(in shape: S) -> some View {
        _glassEffect(.monogram, in: shape)
    }
    
}
