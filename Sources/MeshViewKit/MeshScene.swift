import AppKit
import RealityKit

/// The entities a `MeshViewV1` shows: the model, scaled into a unit sphere
/// at the origin, and a camera with a light that moves with it, so the side
/// facing the viewer is always lit.
@MainActor
final class MeshScene {

    let root = Entity()
    let camera = Entity()
    private var model: ModelEntity?

    private static let roughness: Float = 0.55

    init() {
        camera.components.set(PerspectiveCameraComponent(near: Float(OrbitCamera.nearClip), fieldOfViewInDegrees: Float(OrbitCamera.fieldOfViewDegrees)))
        let light = DirectionalLight()
        light.light.intensity = 3_000
        camera.addChild(light)                       // a directional light shines down its own −Z, as the camera looks
    }

    /// Shows `mesh` in `color`, replacing what was shown; an empty mesh shows nothing.
    func show(_ mesh: MeshV1, color: NSColor) {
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
    }

    /// Places the camera where `orbit` says.
    func place(_ orbit: OrbitCamera) {
        camera.position = SIMD3<Float>(orbit.position)
        camera.orientation = simd_quatf(vector: SIMD4<Float>(orbit.rotation.vector))
    }
}
