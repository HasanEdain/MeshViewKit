# MeshViewKit — Architecture

A leaf library: it depends on the platform only (Foundation, RealityKit,
SwiftUI, OSLog), never on another local package. Public types carry a version
suffix (`MeshV1`); everything else is `internal`. Geometry is `Double`
throughout and becomes `Float` only where RealityKit's `MeshDescriptor` is
built.

Logging uses subsystem `com.npcdevelopment.meshviewkit`, one category per
area (`MeshViewKitLog`).

## Planned

- **Mesh and STL reading** — Tool: in-repo code, from Spru's importer. Leaves: `meshviewkit-mesh`.
- **Mesh view** — Tool: RealityKit and SwiftUI. Leaves: `meshviewkit-view`.
