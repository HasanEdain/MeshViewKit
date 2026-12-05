import SwiftUI

/// What a `MeshViewV1` draws around the model: the X, Y and Z axes with
/// their ruler, and a grid on the X/Y plane, each on or off and in its own
/// color. Both are on, in white, unless the host says otherwise.
public nonisolated struct AxesStyleV1: Equatable, Sendable {

    /// Whether the axes and the ruler's ticks along them are drawn.
    public var showsAxes: Bool
    public var axesColor: Color
    /// Whether the grid on the X/Y plane is drawn.
    public var showsGrid: Bool
    public var gridColor: Color

    public init(showsAxes: Bool = true, axesColor: Color = .white, showsGrid: Bool = true, gridColor: Color = .white) {
        self.showsAxes = showsAxes
        self.axesColor = axesColor
        self.showsGrid = showsGrid
        self.gridColor = gridColor
    }

    /// The axes and the grid, both white.
    public static let standard = AxesStyleV1()

    /// Nothing drawn around the model.
    public static let hidden = AxesStyleV1(showsAxes: false, showsGrid: false)
}
