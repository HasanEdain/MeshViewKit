import RealityKit
import SwiftUI

/// A 3D view of a mesh. Drag to orbit; the buttons zoom (in, fit, out) and
/// turn it to Home or to look along X, Y or Z, and a gizmo shows which way
/// each axis points. A trackpad pinch zooms too when `allowsPinchZoom` is
/// set, and a two-finger drag slides the view when `allowsPan` is; both are
/// off unless the host turns them on, since a gesture on a 3D view can move
/// it by accident. Home, the axis views and Fit centre it again. A new mesh keeps the view where it was. The axes,
/// with a ruler that follows the zoom, and a grid on the X/Y plane sit at
/// the model's origin, as `axesStyle` asks. `onShown` hears when each new
/// mesh first reaches the screen, and how long that took.
public struct MeshViewV1: View {

    let mesh: MeshV1
    let color: Color
    let axesStyle: AxesStyleV1
    let allowsPinchZoom: Bool
    let allowsPan: Bool
    let onShown: ((MeshShownV1) -> Void)?

    @State private var camera = OrbitCamera.home
    @State private var dragStart: OrbitCamera?
    /// The zoom when the pinch began; a pinch's magnification is relative to it.
    @State private var pinchStartZoom: Double?
    @State private var scene = MeshScene()
    @State private var viewSize = CGSize.zero
    @State private var rulerLabels: [RulerLabelAnchor] = []

    public static let defaultColor = Color(nsColor: .systemTeal)

    private static let padding: CGFloat = 8

    public init(mesh: MeshV1, color: Color = Self.defaultColor, axesStyle: AxesStyleV1 = .standard,
                allowsPinchZoom: Bool = false, allowsPan: Bool = false, onShown: ((MeshShownV1) -> Void)? = nil) {
        self.init(mesh: mesh, color: color, axesStyle: axesStyle, camera: .home, allowsPinchZoom: allowsPinchZoom,
                  allowsPan: allowsPan, onShown: onShown)
    }

    /// Starts the camera at `camera`, so a preview can show a zoom.
    init(mesh: MeshV1, color: Color = Self.defaultColor, axesStyle: AxesStyleV1 = .standard, camera: OrbitCamera,
         allowsPinchZoom: Bool = false, allowsPan: Bool = false, onShown: ((MeshShownV1) -> Void)? = nil) {
        self.mesh = mesh
        self.color = color
        self.axesStyle = axesStyle
        self.allowsPinchZoom = allowsPinchZoom
        self.allowsPan = allowsPan
        self.onShown = onShown
        _camera = State(initialValue: camera)
    }

    public var body: some View {
        RealityView { content in
            content.camera = .virtual
            content.add(scene.root)
            content.add(scene.camera)
            scene.frameUpdates = content.subscribe(to: SceneEvents.Update.self) { [scene] _ in scene.frameUpdated() }
            scene.place(camera)
        } update: { _ in
            scene.place(camera)
        }
        .gesture(orbit)
        .simultaneousGesture(pinch, including: allowsPinchZoom ? .all : .none)
        .background {
            if allowsPan {
                TrackpadPan { camera = camera.panned(by: $0, viewHeight: viewSize.height) }
            }
        }
        .onChange(of: mesh, initial: true) { showMesh() }
        .onChange(of: color) { showMesh() }
        .onGeometryChange(for: CGSize.self) { $0.size } action: { viewSize = $0 }
        .onChange(of: axesInputs, initial: true) { showAxes() }
        .overlay { RulerLabels(labels: placedLabels, color: axesStyle.axesColor) }
        .overlay(alignment: .topTrailing) { ViewControls(camera: $camera).padding(Self.padding) }
        .overlay(alignment: .bottomTrailing) { OrientationGizmo(camera: camera).padding(Self.padding) }
        .overlay {
            if mesh.triangleCount == 0 {
                Text("No model").foregroundStyle(.secondary)
            }
        }
    }

    private var axesInputs: AxesInputs {
        AxesInputs(mesh: mesh, camera: camera, viewHeight: viewSize.height, style: axesStyle)
    }

    /// The labels to draw, clear of the model, placed again whenever the
    /// camera moves and once the model's collision shape lands.
    private var placedLabels: [PlacedLabel] {
        _ = scene.occluderVersion
        return LabelArrangement.arrange(rulerLabels, camera: camera, viewSize: viewSize,
                                        measure: RulerLabels.size(of:), isHidden: { scene.hides($0, from: camera) })
    }

    private func showMesh() {
        scene.onShown = onShown
        scene.show(mesh, color: NSColor(color))
    }

    /// Rebuilds the axes and logs how long it took (`view.axesBuilt`).
    private func showAxes() {
        let clock = ContinuousClock()
        let started = clock.now
        let content = axesInputs.content
        scene.showAxes(content.segments, style: axesStyle)
        rulerLabels = content.labels
        let json = #"{"event": "view.axesBuilt", "v": 1, "segments": \#(content.segments.count), "labels": \#(content.labels.count), "ms": \#((clock.now - started).milliseconds)}"#
        MeshViewKitLog.view.notice("\(json, privacy: .public)")
    }

    private var pinch: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let start = pinchStartZoom ?? camera.zoom
                pinchStartZoom = start
                camera = camera.zoom(from: start, magnifiedBy: value.magnification)
            }
            .onEnded { _ in pinchStartZoom = nil }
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

#Preview("Axes only") {
    MeshViewV1(mesh: PreviewMeshes.boxAndWedge, axesStyle: AxesStyleV1(showsGrid: false)).frame(width: 480, height: 360)
}

#Preview("Grid only") {
    MeshViewV1(mesh: PreviewMeshes.boxAndWedge, axesStyle: AxesStyleV1(showsAxes: false)).frame(width: 480, height: 360)
}

#Preview("Host colors") {
    MeshViewV1(mesh: PreviewMeshes.boxAndWedge, axesStyle: AxesStyleV1(axesColor: .yellow, gridColor: .gray))
        .frame(width: 480, height: 360)
}

#Preview("No axes or grid") {
    MeshViewV1(mesh: PreviewMeshes.boxAndWedge, axesStyle: .hidden).frame(width: 480, height: 360)
}

#Preview("Zoomed in") {
    MeshViewV1(mesh: PreviewMeshes.boxAndWedge, camera: OrbitCamera.home.zoomed(by: 8)).frame(width: 480, height: 360)
}

#Preview("Zoomed out") {
    MeshViewV1(mesh: PreviewMeshes.boxAndWedge, camera: OrbitCamera.home.zoomed(by: 0.2)).frame(width: 480, height: 360)
}

#Preview("Looking down Z") {
    MeshViewV1(mesh: PreviewMeshes.boxAndWedge, camera: .alongZ).frame(width: 480, height: 360)
}

#Preview("Far from the origin") {
    MeshViewV1(mesh: PreviewMeshes.farFromOrigin).frame(width: 480, height: 360)
}

#Preview("Pinch to zoom") {
    MeshViewV1(mesh: PreviewMeshes.boxAndWedge, allowsPinchZoom: true).frame(width: 480, height: 360)
}

#Preview("Pan") {
    MeshViewV1(mesh: PreviewMeshes.boxAndWedge, allowsPinchZoom: true, allowsPan: true).frame(width: 480, height: 360)
}

#Preview("Empty") {
    MeshViewV1(mesh: MeshV1()).frame(width: 480, height: 360)
}
