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
  takes `vertex` lines three at a time. **`ASCIISTLScanner`** finds them in
  the UTF-8 bytes, breaking lines where `Character.isNewline` would (`\r\n`
  once) and splitting fields on spaces and tabs; a line with any non-ASCII
  byte is split as text, so its fields are as `Character`s split them
  (`ReadSpeedSpike`: 170 ms to 9, optimized, for 11,180 triangles).
  `BinarySTLParser` skips each stored normal. An empty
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
- With `allowsPinchZoom`, a `MagnifyGesture` beside the drag sets the zoom
  from the zoom it began at (`OrbitCamera.zoom(from:magnifiedBy:)`, within
  `zoomRange`, leaving the angles to any drag); off, the gesture is masked
  out. Off by default, per the standard.
- `OrbitCamera.target` is the point the camera looks at and turns about,
  the origin (the model's centre) unless panned; turning and zooming keep
  it, `centred` (Home, the axis views, Fit) clears it. With `allowsPan`,
  `TrackpadPan` watches scroll events over the view through a local
  `NSEvent` monitor (SwiftUI has no scroll gesture on macOS), taking only a
  trackpad's precise, non-momentum deltas, and `panned(by:viewHeight:)`
  moves the target so the content under the fingers moves as far as they do.
  The axes' reach and fade are measured from the target (`AxesLayout.focus`),
  snapped to whole camera distances in `AxesInputs` so short pans don't
  rebuild them.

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

## Axes and grid

- `AxesStyleV1` (public) is the host's choice: axes (with their ticks) and
  grid, each on or off and its color; `.standard` is both, white, and is
  `MeshViewV1`'s default; `.hidden` is neither.
- `AxesInputs` holds what the axes are built from: the model's placement
  (none for an empty mesh, which shows no axes), the camera with its angles
  rounded to `angleStep` (15°) and its target to whole camera distances,
  the view's height and the style. The view rebuilds them only when it
  changes, so an orbit rebuilds them once a step, not every frame.
- `AxesLayout` places everything as `AxesSegment`s in view coordinates,
  through `ModelPlacement` in `Double`; nothing sits under a transformed
  parent, so `Float` is reached only at the mesh, with view-sized numbers.
  The axes are plain lines, no arrowheads, through the model's origin. Ticks
  lie across X and Y on the X/Y plane, and across Z along X, every minor
  spacing, every tenth twice as long. Grid lines run every labelled spacing
  on the model's X/Y plane, leaving out those under the axes. Widths and
  tick lengths are in screen points at the target. Lines run as far as the
  reach (`AxesFade.reachPerCameraDistance` camera distances from the
  target), cut into pieces so each can fade. Every piece and label stops at
  `NearClipPlane`, half the camera's distance in front of it, so an axis
  pointing at the viewer ends there instead of running past the lens, where
  a bar sized for the target would fill the view. Rounding the camera's
  angles moves it at most about a fifth of its distance, inside that
  margin. A tick or grid-line count over
  `maximumLines`, or past exact `Double` integers, is skipped and logged.
- `AxesFade` gives a piece its band by its middle's distance from the
  target: opaque for the first third of the reach, then stepping down to
  nothing at it. The grid's base opacity is lower than the axes'.
- `AxesMesh` makes every segment a square bar (eight corners, twelve
  triangles, wound outward as the model is) in one mesh, each triangle
  naming its part and band's material; `MeshScene.showAxes` gives it one
  transparent `UnlitMaterial` per part and band, drawn with depth, so the
  model hides what is behind it.

## Ruler labels

- `AxesLayout.labelAnchors` gives a `RulerLabelAnchor` (point, axis, text,
  index, fade) for each labelled tick within reach and one "0" at the
  origin, nearest the origin first. They come with the bars in
  `AxesContent`, rebuilt only when `AxesInputs` changes.
- Every frame, `LabelArrangement.arrange` places them for the camera:
  - `LabelPlacement` puts a label a quarter turn clockwise on screen from
    the way its axis points, so its side turns smoothly with the orbit and
    never jumps across the axis.
  - Each label takes the smallest step (1, 2, 5, 10, 20…, `steps`) at which
    it clears the labels that step away on both sides (`localStep`), and
    shows only if its index is a multiple. The step is local, so crowding
    far out never thins labels near the viewer, and it is chosen from every
    label, hidden or not, so the model never changes it.
  - A label is dropped when the model hides its tick or covers any probe
    of its frame (corners and middle, unprojected to the tick's depth):
    hidden, never moved.
  - `LabelLayout.kept` drops what still crowds across axes.
- Whether the model hides a point is a ray cast (`OrbitCamera.occlusionRay`,
  stopping `occlusionClearance` short so a tick on the model's surface
  isn't hidden by it) against a collision shape `MeshScene` builds from the
  model's triangles in the background; `occluderVersion` re-places the
  labels when it lands. `OcclusionSpike` (run with `MESHVIEWKIT_SPIKES=1`)
  measured 100 casts at 0.3 ms per frame at any size, and the shape at 1.8 s
  with a longest main-thread stall of 50 ms for a million triangles.
- `RulerLabels` only draws `PlacedLabel`s; one `NSFont` both measures and
  draws, so a label fills exactly the frame it was tested in.

## When the model is on screen

- `MeshScene.show` times building the model and keeps it as awaiting its
  frame; the `RealityView`'s `SceneEvents.Update` subscription calls
  `frameUpdated`, which reports the first update after (the frame that draws
  it) once, as a `MeshShownV1` to `MeshViewV1`'s `onShown`, and logs
  `view.shown`. A mesh replaced before it is drawn, or an empty one, is never
  reported. `MeshViewV1.showAxes` logs each rebuild as `view.axesBuilt`.

