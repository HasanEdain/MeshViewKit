nonisolated extension Duration {

    /// Whole milliseconds, rounded down, as the log events carry them.
    var milliseconds: Int {
        Int(components.seconds * 1_000) + Int(components.attoseconds / 1_000_000_000_000_000)
    }
}
