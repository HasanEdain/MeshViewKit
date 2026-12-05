# MeshViewKit — Architecture

A leaf library: it depends on the platform only (Foundation, RealityKit,
SwiftUI, OSLog), never on another local package. Public types carry a version
suffix (`MeshV1`); everything else is `internal`. Geometry is `Double`
throughout and becomes `Float` only where RealityKit's `MeshDescriptor` is
built.

It supports macOS 15 and later, the first with `RealityView` on the Mac.
A host's need for newer API raises the floor; nothing else does.

Logging uses subsystem `com.npcdevelopment.meshviewkit`, one category per
area (`MeshViewKitLog`).

## Mesh and STL reading

- `MeshV1` holds `TriangleV1`s (three `SIMD3<Double>` vertices, normal from
  the winding) and a `BoundingBoxV1` computed once at `init`.
- `STLReaderV1` (public) tells the format with `STLFormat`: data whose length
  is exactly `BinarySTLLayout.length(triangleCount:)` is binary, anything
  else ASCII. `ASCIISTLParser` needs UTF-8 text starting with `solid` and
  takes `vertex` lines three at a time, lines split on any newline (`\r\n`
  is one `Character`); `BinarySTLParser` skips each stored normal. An empty
  solid either way is an empty mesh. Every byte read goes through
  `Data.readUInt32LE(at:)`, which returns `nil` past the end.
- Errors are typed (`throws(STLReadErrorV1)`); a non-finite vertex is an
  error, so a mesh's box is always finite. Both entry points log
  `reading.read` or `reading.failed`.
- Tests read OpenSCAD 2026.10.31's own ASCII and binary export of one model
  (`Tests/MeshViewKitTests/Resources`) and check both give the same mesh.

## Mesh view

- `MeshViewV1` (public) shows a `MeshV1` in a `RealityView` with a virtual
  camera. `MeshScene` holds the entities: the model, scaled by
  `1 / fittingRadius` and centered, so every mesh sits in a unit sphere at
  the origin, and a camera carrying a directional light. Corners carry their
  face normal (`renderData`), so facets shade flat.
- `OrbitCamera` is the camera as a value: `yaw` about Z, `pitch` clamped to
  ±π/2, `zoom` (1 fits). Screen right is always level, so the view never
  rolls; the X, Y and Z views are exact. Its math is unit-tested; the view
  only applies it.
- A drag turns the camera from where the drag began; buttons
  (`ViewControls`) set Home, the axis views and the zoom. A new mesh keeps
  the camera. `OrientationGizmo` draws the world axes through the camera's
  right and up.
