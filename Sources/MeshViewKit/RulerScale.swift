import Foundation

/// The ruler's spacing at one zoom: minor ticks every `10^exponent` model
/// units, labelled ticks ten times that. The exponent is the smallest whose
/// minor ticks are at least `minimumMinorSpacing` points apart on screen, so
/// the ruler steps by a power of ten as the view zooms past each threshold.
nonisolated struct RulerScale: Equatable {

    let exponent: Int

    /// The closest two minor ticks may come on screen, in points.
    static let minimumMinorSpacing = 8.0

    /// The ruler for a view showing `pointsPerUnit` screen points per model
    /// unit; `nil` when that isn't a positive finite number, or the spacing
    /// it calls for isn't one either.
    init?(pointsPerUnit: Double) {
        guard let exponent = Self.exponent(pointsPerUnit: pointsPerUnit) else {
            MeshViewKitLog.view.error("no ruler for \(pointsPerUnit, privacy: .public) points per unit")
            return nil
        }
        self.exponent = exponent
    }

    /// Model units between minor ticks.
    var minor: Double {
        Self.spacing(exponent)
    }

    /// Model units between labelled ticks, and between grid lines.
    var major: Double {
        Self.spacing(exponent + 1)
    }

    /// The label for the `index`th labelled tick from the origin (negative
    /// on the axis's negative side), with as many decimals as the spacing
    /// needs and none more. Computed from the index, never by adding up
    /// spacings, so no rounding error builds along the axis. The origin
    /// reads "0" at every spacing.
    func label(forMajorTick index: Int) -> String {
        guard index != 0 else { return "0" }
        let decimals = max(0, -(exponent + 1))
        return String(format: "%.\(decimals)f", locale: Locale(identifier: "en_US_POSIX"), Double(index) * major)
    }

    private static func exponent(pointsPerUnit: Double) -> Int? {
        guard pointsPerUnit.isFinite, pointsPerUnit > 0 else { return nil }
        let estimate = log10(minimumMinorSpacing / pointsPerUnit).rounded(.up)
        guard abs(estimate) < Double(Int32.max) else { return nil }
        // log10 can land a hair either side of an exact power; settle on the
        // smallest exponent that actually clears the minimum.
        var exponent = Int(estimate)
        while spacing(exponent - 1) * pointsPerUnit >= minimumMinorSpacing { exponent -= 1 }
        while spacing(exponent) * pointsPerUnit < minimumMinorSpacing { exponent += 1 }
        guard spacing(exponent) > 0, spacing(exponent + 1).isFinite else { return nil }
        return exponent
    }

    private static func spacing(_ exponent: Int) -> Double {
        pow(10, Double(exponent))
    }
}
