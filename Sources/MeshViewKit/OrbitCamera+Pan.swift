import simd

/// Panning: sliding the view by moving the point the camera turns about.
nonisolated extension OrbitCamera {

    /// The camera with its target moved so the content at the target slides
    /// `delta` points across a view `viewHeight` tall (x right, y down), as a
    /// scrolled document's content would: the camera moves the other way.
    /// A delta or view that isn't finite and usable changes nothing.
    func panned(by delta: SIMD2<Double>, viewHeight: Double) -> OrbitCamera {
        let pointsPerViewUnit = pointsPerViewUnit(viewHeight: viewHeight)
        guard delta.x.isFinite, delta.y.isFinite, pointsPerViewUnit.isFinite, pointsPerViewUnit > 0 else { return self }
        var panned = self
        panned.target += (up * delta.y - right * delta.x) / pointsPerViewUnit
        return panned
    }

    /// The camera looking at the model's centre again, its angles and zoom kept.
    var centred: OrbitCamera {
        var centred = self
        centred.target = .zero
        return centred
    }
}
