import AppKit
import RealityKit

/// The entities a `MeshViewV1` shows: the model, scaled into a unit sphere
/// at the origin, its axes and grid, and a camera with a light that moves
/// with it, so the side facing the viewer is always lit.
@MainActor
final class MeshScene {

    let root = Entity()
    let camera = Entity()
    private var model: ModelEntity?
    private var axes: ModelEntity?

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
