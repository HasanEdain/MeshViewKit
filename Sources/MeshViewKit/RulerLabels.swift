import SwiftUI
import simd

/// The ruler's numbers, drawn over the view and always on top: each label
/// projected to where its tick is seen, set beside its axis, faded with it,
/// and left out where it would crowd a label nearer the origin.
struct RulerLabels: View {

    /// In priority order, nearest the origin first.
    let labels: [RulerLabelAnchor]
    let camera: OrbitCamera
    let color: Color

    private static let font = Font.caption2.monospacedDigit()
    /// How far along its axis, in view units, a label looks to find which
    /// way the axis runs on screen.
    private static let directionStep = 0.01

    var body: some View {
        Canvas { context, size in
            let placed = labels.compactMap { place($0, in: context, size: size) }
            for index in LabelLayout.kept(placed.map(\.frame)) {
                var layer = context
                layer.opacity = placed[index].opacity
                layer.draw(placed[index].text, in: placed[index].frame)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func place(_ label: RulerLabelAnchor, in context: GraphicsContext, size: CGSize)
        -> (frame: CGRect, text: GraphicsContext.ResolvedText, opacity: Double)? {
        guard let anchor = camera.project(label.point, viewSize: size) else { return nil }
        let text = context.resolve(Text(label.text).font(Self.font).foregroundStyle(color))
        let along = camera.project(label.point + label.axis * Self.directionStep, viewSize: size)
            .map { CGVector(dx: $0.x - anchor.x, dy: $0.y - anchor.y) }
        return (LabelPlacement.frame(anchor: anchor, along: along, size: text.measure(in: size)), text, label.opacity)
    }
}

#Preview("Home") {
    RulerLabels(labels: PreviewMeshes.labels(), camera: .home, color: .white)
        .frame(width: 480, height: 360)
        .background(.black)
}

#Preview("Along Z") {
    RulerLabels(labels: PreviewMeshes.labels(), camera: .alongZ, color: .white)
        .frame(width: 480, height: 360)
        .background(.black)
}

#Preview("No labels") {
    RulerLabels(labels: [], camera: .home, color: .white)
        .frame(width: 480, height: 360)
        .background(.black)
}
