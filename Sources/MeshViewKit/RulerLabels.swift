import AppKit
import SwiftUI

/// The ruler's numbers, drawn over the view where `LabelArrangement` put
/// them, each faded with its tick.
struct RulerLabels: View {

    let labels: [PlacedLabel]
    let color: Color

    /// One font for measuring and drawing, so a label fills exactly the
    /// frame it was placed by.
    private static let font = NSFont.monospacedDigitSystemFont(
        ofSize: NSFont.preferredFont(forTextStyle: .caption2).pointSize, weight: .regular)

    /// `text`'s size on screen in the labels' font.
    static func size(of text: String) -> CGSize {
        NSAttributedString(string: text, attributes: [.font: font]).size()
    }

    var body: some View {
        Canvas { context, _ in
            for label in labels {
                var layer = context
                layer.opacity = label.opacity
                layer.draw(Text(label.text).font(Font(Self.font as CTFont)).foregroundStyle(color), in: label.frame)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview("Home") {
    RulerLabels(labels: PreviewMeshes.placedLabels(camera: .home), color: .white)
        .frame(width: PreviewMeshes.labelViewSize.width, height: PreviewMeshes.labelViewSize.height)
        .background(.black)
}

#Preview("Along Z") {
    RulerLabels(labels: PreviewMeshes.placedLabels(camera: .alongZ), color: .white)
        .frame(width: PreviewMeshes.labelViewSize.width, height: PreviewMeshes.labelViewSize.height)
        .background(.black)
}

#Preview("No labels") {
    RulerLabels(labels: [], color: .white)
        .frame(width: PreviewMeshes.labelViewSize.width, height: PreviewMeshes.labelViewSize.height)
        .background(.black)
}
