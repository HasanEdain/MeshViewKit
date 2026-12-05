import simd

nonisolated extension MeshV1 {

    /// What RealityKit draws: each triangle's corners as `Float`, the one
    /// place precision is given up, with the face normal on every corner,
    /// so each facet shades flat and the tessellation stays legible.
    var renderData: (positions: [SIMD3<Float>], normals: [SIMD3<Float>], indices: [UInt32]) {
        var positions: [SIMD3<Float>] = [], normals: [SIMD3<Float>] = []
        positions.reserveCapacity(triangleCount * 3)
        normals.reserveCapacity(triangleCount * 3)
        for triangle in triangles {
            let normal = SIMD3<Float>(triangle.normal)
            for corner in [triangle.a, triangle.b, triangle.c] {
                positions.append(SIMD3<Float>(corner))
                normals.append(normal)
            }
        }
        return (positions, normals, (0 ..< UInt32(positions.count)).map { $0 })
    }

    /// The radius of the sphere around the box, the size the view scales to
    /// one. A mesh with no extent counts as size one, so nothing divides by zero.
    var fittingRadius: Double {
        let radius = length(boundingBox.size) / 2
        return radius > 0 ? radius : 1
    }
}
