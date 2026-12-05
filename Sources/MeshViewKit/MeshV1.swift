import simd

/// A triangle mesh, the kit's model of a solid: what an STL reader returns
/// and `MeshViewV1` shows. Coordinates are `Double` throughout; they become
/// `Float` only where RealityKit's mesh is built.
public nonisolated struct MeshV1: Equatable, Sendable {

    public let triangles: [TriangleV1]

    /// The box enclosing every vertex (empty for an empty mesh). Computed
    /// once here: the mesh is immutable, so it never goes stale.
    public let boundingBox: BoundingBoxV1

    public init(triangles: [TriangleV1] = []) {
        self.triangles = triangles
        self.boundingBox = triangles.reduce(.empty) { box, triangle in
            box.union(with: triangle.a).union(with: triangle.b).union(with: triangle.c)
        }
    }

    public var triangleCount: Int { triangles.count }
}
