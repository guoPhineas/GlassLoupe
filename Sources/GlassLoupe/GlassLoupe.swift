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
}

