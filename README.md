# MeshViewKit

Release: GitHub Public

A SwiftUI view of a 3D mesh for macOS, built on RealityKit: read an STL file
(ASCII or binary) and look at it. Drag to orbit; zoom with buttons, and,
where the host turns them on, pinch a trackpad to zoom and drag two fingers
to slide the view (both off by default: a gesture on a 3D view can move it
by accident); Home, Fit and the X, Y and Z views bring it back square and
centred, and a small gizmo shows which way is which.

The axes, with a ruler along them, and a grid on the X/Y plane can be
shown, each switched and colored by the host. They sit at the model's own origin
and reach to the edge of the view, so a model far from the origin shows
none: Fit frames the model, never the axes. They stop short of the camera,
so an axis pointing straight at you, as Z does seen from above, shows as a
point at the origin. The ruler is labelled at a power
of ten that suits the zoom (every 1, 10 or 100 units, say, as the model's
size on screen calls for), stepping as you zoom, with minor ticks a tenth of
that between; the grid follows it. No unit is shown: the units are the model's.
Numbers sit beside the labelled ticks, always on the same side of their
axis; where an axis recedes and they would crowd, they thin evenly (every
second, then every fifth). The model hides the axes, the grid and any
number it would cover. Its build plan is in `PLAN.md`.

Used by SCADEditor, a native OpenSCAD editor, to show a render.

## Reading an STL

`STLReaderV1.mesh(contentsOf:)` reads an ASCII or binary STL into a
`MeshV1`: its triangles, in `Double`, and their bounding box. The format is
told by the file's length, not by a leading `solid`, which some binary files
begin with too. A file that can't be read throws an `STLReadErrorV1` saying
why, in words that carry no path and none of the file's text.

## Log events

Subsystem `com.npcdevelopment.meshviewkit`, categories `reading` and
`view`; one JSON object per message, as the hosts' logging format expects:

- `{"event": "reading.read", "v": 1, "format": "ascii" | "binary", "triangles": N}`
- `{"event": "reading.failed", "v": 1, "reason": "<STLReadErrorV1 case>"}`
- `{"event": "view.shown", "v": 1, "triangles": N, "buildMs": N, "frameMs": N}`:
  a new mesh's first frame, `buildMs` making its model and `frameMs` from
  then to the frame that draws it (RealityKit's start-up included, the first
  time). A host hears the same through `MeshViewV1`'s `onShown`, as a
  `MeshShownV1`.
- `{"event": "view.axesBuilt", "v": 1, "segments": N, "labels": N, "ms": N}`:
  the axes, grid and ruler rebuilt for a new model, zoom, size or style.

## Licence

MIT; see `LICENSE`.
