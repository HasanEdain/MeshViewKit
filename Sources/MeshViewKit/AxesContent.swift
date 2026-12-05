/// What the axes draw for one set of `AxesInputs`: the bars in the scene,
/// and the ruler's labels for the overlay.
nonisolated struct AxesContent: Equatable {

    let segments: [AxesSegment]
    let labels: [RulerLabelAnchor]

    static let none = AxesContent(segments: [], labels: [])
}
