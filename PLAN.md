# MeshViewKit — Plan

## Version 1.0 — Read an STL and look at it

**Done when:** a host can read an ASCII or binary STL into `MeshV1` and show
it in `MeshViewV1`, with drag to orbit, zoom buttons, Home and X, Y, Z views
and an orientation gizmo, each state covered by a preview. **Status:** open.

- [ ] `meshviewkit-scaffold` — the package builds and its tests run; the owner creates its GitHub repository and pushes.
- [ ] `meshviewkit-mesh` — `MeshV1`, triangles in `Double` with a bounding box, and its ASCII and binary STL readers (from Spru), each failure a typed error that is logged; tests for every format branch and failure.
- [ ] `meshviewkit-view` — `MeshViewV1`, a RealityKit view of a `MeshV1`: drag to orbit, zoom in, fit and zoom out buttons, Home and X, Y, Z views, an orientation gizmo, and previews of an empty and a loaded mesh.
