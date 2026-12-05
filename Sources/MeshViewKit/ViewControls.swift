import SwiftUI

/// The buttons that move a `MeshViewV1`'s camera: Home and the three axis
/// views across the top, zoom in, fit and zoom out down the side.
struct ViewControls: View {

    @Binding var camera: OrbitCamera

    private static let spacing: CGFloat = 4

    var body: some View {
        VStack(alignment: .trailing, spacing: Self.spacing) {
            HStack(spacing: Self.spacing) {
                Button("Home", systemImage: "house") { camera = .home }
                    .labelStyle(.iconOnly)
                    .help("Home view")
                Button("X") { camera = .alongX }.help("Look along X, from the right")
                Button("Y") { camera = .alongY }.help("Look along Y, from the front")
                Button("Z") { camera = .alongZ }.help("Look along Z, from above")
            }
            VStack(spacing: Self.spacing) {
                Button("Zoom In", systemImage: "plus.magnifyingglass") { camera = camera.zoomed(by: OrbitCamera.zoomStep) }
                    .help("Zoom in")
                Button("Fit", systemImage: "arrow.up.left.and.down.right.magnifyingglass") { camera = camera.centred; camera.zoom = 1 }
                    .help("Fit the model to the view, centred")
                Button("Zoom Out", systemImage: "minus.magnifyingglass") { camera = camera.zoomed(by: 1 / OrbitCamera.zoomStep) }
                    .help("Zoom out")
            }
            .labelStyle(.iconOnly)
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }
}

#Preview {
    @Previewable @State var camera = OrbitCamera.home
    ViewControls(camera: $camera).padding()
}
