import CoreGraphics

/// A ruler label ready to draw: its text, where on screen, and how faded.
nonisolated struct PlacedLabel: Equatable {

    let text: String
    let frame: CGRect
    let opacity: Double
}
