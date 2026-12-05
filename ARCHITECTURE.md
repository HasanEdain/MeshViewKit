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
  camera. `MeshScene` holds the entities: the model, placed by
  `ModelPlacement` (centered on its box and scaled by `1 / fittingRadius`),
  so every mesh sits in a unit sphere at the origin, and a camera carrying a
  directional light. Corners carry their face normal (`renderData`), so
  facets shade flat.
- `OrbitCamera` is the camera as a value: `yaw` about Z, `pitch` clamped to
  ±π/2, `zoom` (1 fits). Screen right is always level, so the view never
  rolls; the X, Y and Z views are exact. Its math is unit-tested; the view
  only applies it.
- A drag turns the camera from where the drag began; buttons
  (`ViewControls`) set Home, the axis views and the zoom. A new mesh keeps
  the camera. `OrientationGizmo` draws the world axes through the camera's
  right and up.

## Axes arithmetic

- `ModelPlacement` is the model's one transform into the view; anything
  drawn in model coordinates goes through it, so the axes sit at the
  model's origin, not the view's.
- `OrbitCamera+Projection` projects a view point to the screen (origin top
  left, y down) with RealityKit's own perspective: a vertical field of view,
  square points, and `nil` nearer than `nearClip`, which `MeshScene` also
  sets on the camera so the two can't drift. `pointsPerViewUnit` is the
  scale at the camera's target.
- `RulerScale` takes screen points per model unit and picks the smallest
  power of ten whose minor ticks are at least `minimumMinorSpacing` (8)
  points apart; labelled ticks and grid lines are ten minor ticks apart. A
  label is computed from its tick's index, never by summing spacings; it
  shows just the decimals the spacing needs, always with a point
  (`en_US_POSIX`), and the origin reads "0". A zoom that isn't a positive
  finite number, or would need a spacing that isn't one, gives no ruler and
  logs.
- `LabelLayout.kept` keeps each label unless it comes within `gap` (4)
  points of one already kept; the caller orders them by priority.
- Tested at every step threshold from 10⁻⁶ to 10⁶ and a sweep of zooms,
  bad zooms, labels at `Int.max` and `Int.min`, the near clip, an empty
  view and the overlap edges.
