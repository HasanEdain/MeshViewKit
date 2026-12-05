# MeshViewKit

Release: GitHub Public

A SwiftUI view of a 3D mesh for macOS, built on RealityKit: read an STL file
(ASCII or binary) and look at it. Drag to orbit; zoom with buttons, not a
pinch; Home and the X, Y and Z views bring it back square, and a small gizmo
shows which way is which. Its build plan is in `PLAN.md`.

Used by SCADEditor, a native OpenSCAD editor, to show a render.

## Reading an STL

`STLReaderV1.mesh(contentsOf:)` reads an ASCII or binary STL into a
`MeshV1`: its triangles, in `Double`, and their bounding box. The format is
told by the file's length, not by a leading `solid`, which some binary files
begin with too. A file that can't be read throws an `STLReadErrorV1` saying
why, in words that carry no path and none of the file's text.

## Log events

Subsystem `com.npcdevelopment.meshviewkit`, category `reading`; one JSON
object per message, as the hosts' logging format expects:

- `{"event": "reading.read", "v": 1, "format": "ascii" | "binary", "triangles": N}`
- `{"event": "reading.failed", "v": 1, "reason": "<STLReadErrorV1 case>"}`

## Licence

MIT; see `LICENSE`.
