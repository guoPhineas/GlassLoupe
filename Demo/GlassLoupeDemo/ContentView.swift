import GlassLoupe
import SwiftUI

struct ContentView: View {
    private let loupeDiameter: CGFloat = 148

    @State private var loupeCenter: CGPoint?

    var body: some View {
        GeometryReader { geometry in
            let canvasSize = geometry.size
            let center = loupeCenter ?? CGPoint(
                x: canvasSize.width * 0.5,
                y: canvasSize.height * 0.58
            )

            ZStack {
                backgroundImage

                VStack(spacing: 10) {
                    Text("Glass Loupe")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))

                    Text("Drag the circle across the image")
                        .font(.callout.weight(.medium))
                        .foregroundStyle(.white.opacity(0.72))
                }
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.45), radius: 12, y: 4)
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.top, 72)
                .allowsHitTesting(false)

                loupe
                    .position(center)
                    .gesture(dragGesture(in: canvasSize))
            }
            .coordinateSpace(name: "loupeCanvas")
            .ignoresSafeArea()
            .onChange(of: canvasSize, initial: true) { _, newSize in
                guard let loupeCenter else { return }
                self.loupeCenter = clamped(loupeCenter, in: newSize)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var backgroundImage: some View {
        Image("Background")
            .resizable()
            .scaledToFill()
            .overlay {
                LinearGradient(
                    colors: [.black.opacity(0.06), .clear, .black.opacity(0.22)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .accessibilityHidden(true)
    }

    private var loupe: some View {
        Color.clear
            .frame(width: loupeDiameter, height: loupeDiameter)
            .glassMonogram(in: Circle())
            .overlay {
                Circle()
                    .stroke(.white.opacity(0.38), lineWidth: 1)
            }
            .contentShape(Circle())
            .shadow(color: .black.opacity(0.32), radius: 18, y: 10)
            .accessibilityLabel("Glass loupe")
            .accessibilityHint("Drag to magnify another part of the image")
    }

    private func dragGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named("loupeCanvas"))
            .onChanged { value in
                loupeCenter = clamped(value.location, in: size)
            }
    }

    private func clamped(_ point: CGPoint, in size: CGSize) -> CGPoint {
        let radius = loupeDiameter / 2
        return CGPoint(
            x: min(max(point.x, radius), max(radius, size.width - radius)),
            y: min(max(point.y, radius), max(radius, size.height - radius))
        )
    }
}

#Preview {
    ContentView()
}
#Preview {
    TestView()
}

struct TestView: View {
    var body: some View {
        ScrollView {
            Grid {
                GridRow {
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassMonogram(in: Circle())
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassMenu(in: Circle())
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassDock(in: Circle())
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassAppIcons(in: Circle())
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassWidgets(in: Circle())
                }
                GridRow {
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassFacetime(in: Circle())
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassControlCenter(in: Circle())
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassSiri(in: Circle())
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassFocusBorder(in: Circle())
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassKeyboard(in: Circle())
                }
                GridRow {
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassSidebar(in: Circle())
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassControl(in: Circle())
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassCamera(in: Circle())
                    Color.clear
                        .frame(width: 200, height: 200)
                        .glassMonogram(in: Circle())
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background {
            Image("lxh")
                .resizable()
                .aspectRatio(contentMode: .fill)
        }
        .ignoresSafeArea()
    }
}
