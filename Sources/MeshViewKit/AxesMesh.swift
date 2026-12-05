import simd

/// The axes' segments as one mesh: each a square bar of eight corners and
/// twelve triangles, wound counter-clockwise seen from outside as the
/// model is, so the same back faces are culled. Each triangle names its
/// material by part and fade band (`materialIndex`), so one mesh carries
/// every color and opacity.
nonisolated struct AxesMesh {

    private(set) var positions: [SIMD3<Float>] = []
    private(set) var indices: [UInt32] = []
    /// Per triangle, the index of its material.
    private(set) var materials: [UInt32] = []

    /// One material for every part and band.
    static let materialCount = AxesSegment.Part.allCases.count * AxesFade.bandCount

    static func materialIndex(part: AxesSegment.Part, band: Int) -> Int {
        part.rawValue * AxesFade.bandCount + band
    }

    /// A bar's corners around its length, counter-clockwise seen from
    /// beyond its end, as multiples of its two sideways axes.
    private static let corners: [(Double, Double)] = [(1, 1), (-1, 1), (-1, -1), (1, -1)]

    /// Corners 0–3 ring the start, 4–7 the end, each in `corners` order.
    private static let triangles: [(UInt32, UInt32, UInt32)] = {
        var sides: [(UInt32, UInt32, UInt32)] = []
        for corner in UInt32(0) ..< 4 {
            let next = (corner + 1) % 4
            sides += [(corner, next, next + 4), (corner, next + 4, corner + 4)]
        }
        return sides + [(0, 2, 1), (0, 3, 2), (4, 5, 6), (4, 6, 7)]
    }()

    init(_ segments: [AxesSegment]) {
        for segment in segments { addBar(segment) }
    }

    /// A segment with no length, or no finite one, adds nothing.
    private mutating func addBar(_ segment: AxesSegment) {
        let span = segment.end - segment.start
        let barLength = length(span)
        guard barLength > 0, barLength.isFinite else { return }
        let along = span / barLength
        let helper: SIMD3<Double> = abs(along.x) < 0.9 ? SIMD3(1, 0, 0) : SIMD3(0, 1, 0)
        let side = normalize(cross(along, helper))
        let up = cross(along, side)                          // side × up = along, so `corners` turns counter-clockwise
        let half = segment.width / 2
        let first = UInt32(positions.count)
        for end in [segment.start, segment.end] {
            for (s, u) in Self.corners {
                positions.append(SIMD3<Float>(end + (side * s + up * u) * half))
            }
        }
        let material = UInt32(Self.materialIndex(part: segment.part, band: segment.band))
        for (a, b, c) in Self.triangles {
            indices += [first + a, first + b, first + c]
            materials.append(material)
        }
    }
}
