import Foundation

private let marker = "// GLASS_LOUPE_OVERLAY"
private let declarations = """

\(marker)
// Research-only declarations recovered from SwiftUICore symbols.
@available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, *)
public struct _Glass {
  public static var loupe: SwiftUICore::_Glass { get }
  public static var menu: SwiftUICore::_Glass { get }
  public static var dock: SwiftUICore::_Glass { get }
  public static var appIcons: SwiftUICore::_Glass { get }
  public static var widgets: SwiftUICore::_Glass { get }
  public static var facetime: SwiftUICore::_Glass { get }
  public static var controlCenter: SwiftUICore::_Glass { get }
  public static var siri: SwiftUICore::_Glass { get }
  public static var focusBorder: SwiftUICore::_Glass { get }
  public static var keyboard: SwiftUICore::_Glass { get }
  public static var sidebar: SwiftUICore::_Glass { get }
  public static var control: SwiftUICore::_Glass { get }
  public static var camera: SwiftUICore::_Glass { get }
  public static var monogram: SwiftUICore::_Glass { get }
}
@available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, *)
extension SwiftUICore::View {
  nonisolated public func _glassEffect<S>(
    _ glass: SwiftUICore::_Glass,
    in shape: S
  ) -> some SwiftUICore::View where S : SwiftUICore::Shape
}
"""

guard CommandLine.arguments.count == 2 else {
    FileHandle.standardError.write(
        Data("usage: patch-overlay.swift <overlay-root>\n".utf8)
    )
    exit(2)
}

let overlayRoot = URL(fileURLWithPath: CommandLine.arguments[1])
let moduleDirectory = overlayRoot
    .appendingPathComponent("SwiftUICore.swiftmodule", isDirectory: true)
let files = try FileManager.default.contentsOfDirectory(
    at: moduleDirectory,
    includingPropertiesForKeys: nil
)

for file in files where file.lastPathComponent.hasSuffix(".package.swiftinterface") {
    var contents = try String(contentsOf: file, encoding: .utf8)
    guard !contents.contains(marker) else { continue }
    contents += declarations
    try contents.write(to: file, atomically: true, encoding: .utf8)
}

