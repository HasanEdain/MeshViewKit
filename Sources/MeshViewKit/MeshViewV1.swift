import RealityKit
import SwiftUI

/// A 3D view of a mesh. Drag to orbit; the buttons zoom (in, fit, out) and
/// turn it to Home or to look along X, Y or Z, and a gizmo shows which way
/// each axis points. There is no pinch: a magnify gesture on a 3D view
/// moves it by accident. A new mesh keeps the view where it was.
public struct MeshViewV1: View {

    let mesh: MeshV1
    let color: Color

    @State private var camera = OrbitCamera.home
    @State private var dragStart: OrbitCamera?
    @State private var scene = MeshScene()

    public static let defaultColor = Color(nsColor: .systemTeal)

    private static let padding: CGFloat = 8

    public init(mesh: MeshV1, color: Color = Self.defaultColor) {
        self.mesh = mesh
        self.color = color
    }

    public var body: some View {
        RealityView { content in
            content.camera = .virtual
            content.add(scene.root)
            content.add(scene.camera)
            scene.place(camera)
        } update: { _ in
            scene.place(camera)
        }
        .gesture(orbit)
        .onChange(of: mesh, initial: true) { scene.show(mesh, color: NSColor(color)) }
        .onChange(of: color) { scene.show(mesh, color: NSColor(color)) }
        .overlay(alignment: .topTrailing) { ViewControls(camera: $camera).padding(Self.padding) }
        .overlay(alignment: .bottomTrailing) { OrientationGizmo(camera: camera).padding(Self.padding) }
        .overlay {
            if mesh.triangleCount == 0 {
                Text("No model").foregroundStyle(.secondary)
            }
        }
    }

    private var orbit: some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { drag in
                let start = dragStart ?? camera
                dragStart = start
                camera = start.dragged(by: SIMD2(drag.translation.width, drag.translation.height))
            }
            .onEnded { _ in dragStart = nil }
    }
}

#Preview("A box and a wedge") {
    MeshViewV1(mesh: PreviewMeshes.boxAndWedge).frame(width: 480, height: 360)
}

#Preview("A flat plate") {
    MeshViewV1(mesh: PreviewMeshes.plate, color: .orange).frame(width: 480, height: 360)
}

#Preview("Empty") {
    MeshViewV1(mesh: MeshV1()).frame(width: 480, height: 360)
}
