import simd

/// Where a mesh sits in the view: moved so its box is centered at the origin
/// and scaled so its fitting sphere has radius one. Everything drawn in the
/// model's own coordinates (the model, its axes) goes through this one
/// transform, so the axes sit at the model's origin, not the view's.
nonisolated struct ModelPlacement: Equatable {

    /// The model point placed at the view's origin.
    let center: SIMD3<Double>
    /// Model units per view unit.
    let radius: Double

    init(_ mesh: MeshV1) {
        center = mesh.boundingBox.center
        radius = mesh.fittingRadius
    }

    /// View units per model unit.
    var scale: Double {
        1 / radius
    }

    /// Where `point`, in model coordinates, lands in the view.
    func viewPoint(_ point: SIMD3<Double>) -> SIMD3<Double> {
        (point - center) * scale
    }
}
