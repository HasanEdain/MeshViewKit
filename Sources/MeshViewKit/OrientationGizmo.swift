import SwiftUI
import simd

/// A small axis triad turning with the view: each world axis drawn as the
/// camera sees it, the ones pointing away fainter.
struct OrientationGizmo: View {

    let camera: OrbitCamera

    private static let size: CGFloat = 64
    private static let inset: CGFloat = 12
    private static let labelGap: CGFloat = 7
    private static let lineWidth: CGFloat = 2
    private static let awayOpacity = 0.4

    private static let axes: [(axis: SIMD3<Double>, color: Color, label: String)] = [
        (SIMD3(1, 0, 0), .red, "X"), (SIMD3(0, 1, 0), .green, "Y"), (SIMD3(0, 0, 1), .blue, "Z"),
    ]

    var body: some View {
        Canvas { context, size in
            let origin = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - Self.inset
            // Farthest first, so the nearest axis is drawn on top.
            for entry in Self.axes.sorted(by: { dot($0.axis, camera.direction) < dot($1.axis, camera.direction) }) {
                let screen = CGPoint(x: dot(entry.axis, camera.right), y: -dot(entry.axis, camera.up))
                let away = dot(entry.axis, camera.direction) < 0
                let color = entry.color.opacity(away ? Self.awayOpacity : 1)
                var line = Path()
                line.move(to: origin)
                line.addLine(to: CGPoint(x: origin.x + screen.x * radius, y: origin.y + screen.y * radius))
                context.stroke(line, with: .color(color), lineWidth: Self.lineWidth)
                context.draw(Text(entry.label).font(.caption2.bold()).foregroundStyle(color),
                             at: CGPoint(x: origin.x + screen.x * (radius + Self.labelGap),
                                         y: origin.y + screen.y * (radius + Self.labelGap)))
            }
        }
        .frame(width: Self.size, height: Self.size)
        .background(.regularMaterial, in: Circle())
        .accessibilityHidden(true)
    }
}

#Preview("Home") { OrientationGizmo(camera: .home).padding() }
#Preview("Along X") { OrientationGizmo(camera: .alongX).padding() }
#Preview("Along Y") { OrientationGizmo(camera: .alongY).padding() }
#Preview("Along Z") { OrientationGizmo(camera: .alongZ).padding() }
