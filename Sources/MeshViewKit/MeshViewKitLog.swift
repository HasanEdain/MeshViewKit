import os

/// Where the kit's log lines come from: one subsystem, one category per area
/// (the logging standard's shape), so a host can filter them.
nonisolated enum MeshViewKitLog {

    static let subsystem = "com.npcdevelopment.meshviewkit"

    /// Reading a mesh from a file.
    static let reading = Logger(subsystem: subsystem, category: "reading")

    /// Showing a mesh.
    static let view = Logger(subsystem: subsystem, category: "view")
}
