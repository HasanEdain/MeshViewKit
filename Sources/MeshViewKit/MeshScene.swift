import AppKit
import RealityKit

/// The entities a `MeshViewV1` shows: the model, scaled into a unit sphere
/// at the origin, its axes and grid, and a camera with a light that moves
/// with it, so the side facing the viewer is always lit. The model also
/// gets a collision shape, built in the background, so the view can ask
/// whether it hides a ruler label.
@MainActor
@Observable
final class MeshScene {

    @ObservationIgnored let root = Entity()
    @ObservationIgnored let camera = Entity()
    @ObservationIgnored private var model: ModelEntity?
    @ObservationIgnored private var axes: ModelEntity?
    @ObservationIgnored private var occluderTask: Task<Void, Never>?
    /// Counts the collision shapes made, so whatever asks `hides` asks
    /// again once the model can answer.
    private(set) var occluderVersion = 0
    /// Told when a new mesh first reaches the screen.
    @ObservationIgnored var onShown: ((MeshShownV1) -> Void)?
    /// The view's per-frame updates, kept for as long as the scene lives.
    @ObservationIgnored var frameUpdates: EventSubscription?
    /// A mesh built but not yet drawn: when its build began, how long it took.
    @ObservationIgnored private var awaitingFrame: (started: ContinuousClock.Instant, build: Duration, triangles: Int)?

    private static let roughness: Float = 0.55
    private static let clock = ContinuousClock()

    init() {
        camera.components.set(PerspectiveCameraComponent(near: Float(OrbitCamera.nearClip), fieldOfViewInDegrees: Float(OrbitCamera.fieldOfViewDegrees)))
        let light = DirectionalLight()
        light.light.intensity = 3_000
        camera.addChild(light)                       // a directional light shines down its own −Z, as the camera looks
    }

    /// Shows `mesh` in `color`, replacing what was shown; an empty mesh shows nothing.
    func show(_ mesh: MeshV1, color: NSColor) {
        let started = Self.clock.now
        occluderTask?.cancel()
        awaitingFrame = nil
        model?.removeFromParent()
        model = nil
        guard mesh.triangleCount > 0 else { return }
        let data = mesh.renderData
        var descriptor = MeshDescriptor(name: "mesh")
        descriptor.positions = MeshBuffers.Positions(data.positions)
        descriptor.normals = MeshBuffers.Normals(data.normals)
        descriptor.primitives = .triangles(data.indices)
        let resource: MeshResource
        do {
            resource = try MeshResource.generate(from: [descriptor])
        } catch {
            MeshViewKitLog.view.error("the mesh couldn't be made into a model: \(error.localizedDescription, privacy: .public)")
            return
        }
        let entity = ModelEntity(mesh: resource, materials: [SimpleMaterial(color: color, roughness: .float(Self.roughness), isMetallic: false)])
        let placement = ModelPlacement(mesh)
        entity.scale = SIMD3(repeating: Float(placement.scale))
        entity.position = SIMD3<Float>(placement.viewPoint(.zero))
        root.addChild(entity)
        model = entity
        awaitingFrame = (started, Self.clock.now - started, mesh.triangleCount)
        occluderTask = Task { [weak self] in await self?.makeOccluder(for: entity, from: resource) }
    }

    /// Called on every scene update: the first after a new model was added
    /// is the frame that draws it, so it is reported (and logged) once.
    func frameUpdated() {
        guard let awaiting = awaitingFrame else { return }
        awaitingFrame = nil
        let shown = MeshShownV1(triangleCount: awaiting.triangles, build: awaiting.build, firstFrame: Self.clock.now - awaiting.started)
        let json = #"{"event": "view.shown", "v": 1, "triangles": \#(shown.triangleCount), "buildMs": \#(shown.build.milliseconds), "frameMs": \#(shown.firstFrame.milliseconds)}"#
        MeshViewKitLog.view.notice("\(json, privacy: .public)")
        onShown?(shown)
    }

    /// Gives `entity` a collision shape from its own triangles. Until it
    /// lands, nothing is hidden; a newer mesh's task replaces this one.
    private func makeOccluder(for entity: ModelEntity, from resource: MeshResource) async {
        do {
            let shape = try await ShapeResource.generateStaticMesh(from: resource)
            guard !Task.isCancelled, entity === model else { return }
            entity.components.set(CollisionComponent(shapes: [shape]))
            occluderVersion += 1
        } catch {
            MeshViewKitLog.view.error("the model's collision shape couldn't be made, so labels behind it show: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Whether the model stands between the camera and `point`, in view
    /// coordinates. Only the model has a collision shape, so only it hides.
    func hides(_ point: SIMD3<Double>, from orbit: OrbitCamera) -> Bool {
        guard let ray = orbit.occlusionRay(to: point), let scene = root.scene else { return false }
        return !scene.raycast(from: SIMD3<Float>(ray.from), to: SIMD3<Float>(ray.to), query: .any, relativeTo: nil).isEmpty
    }

    /// Shows `segments` as the axes and grid, in `style`'s colors, replacing
    /// what was shown. They are already in view coordinates, so the entity
    /// sits at the root untransformed, and are drawn with depth, so the
    /// model hides what is behind it.
    func showAxes(_ segments: [AxesSegment], style: AxesStyleV1) {
        axes?.removeFromParent()
        axes = nil
        guard !segments.isEmpty else { return }
        let mesh = AxesMesh(segments)
        var descriptor = MeshDescriptor(name: "axes")
        descriptor.positions = MeshBuffers.Positions(mesh.positions)
        descriptor.primitives = .triangles(mesh.indices)
        descriptor.materials = .perFace(mesh.materials)
        let resource: MeshResource
        do {
            resource = try MeshResource.generate(from: [descriptor])
        } catch {
            MeshViewKitLog.view.error("the axes couldn't be made into a model: \(error.localizedDescription, privacy: .public)")
            return
        }
        let entity = ModelEntity(mesh: resource, materials: Self.axesMaterials(style))
        root.addChild(entity)
        axes = entity
    }

    /// One unlit material per part and fade band, in `AxesMesh.materialIndex` order.
    private static func axesMaterials(_ style: AxesStyleV1) -> [any Material] {
        AxesSegment.Part.allCases.flatMap { part in
            (0 ..< AxesFade.bandCount).map { band -> any Material in
                var material = UnlitMaterial(color: NSColor(part == .axes ? style.axesColor : style.gridColor))
                let opacity = part.baseOpacity * AxesFade.opacity(band: band)
                material.blending = .transparent(opacity: .init(floatLiteral: Float(opacity)))
                return material
            }
        }
    }

    /// Places the camera where `orbit` says.
    func place(_ orbit: OrbitCamera) {
        camera.position = SIMD3<Float>(orbit.position)
        camera.orientation = simd_quatf(vector: SIMD4<Float>(orbit.rotation.vector))
    }
}
