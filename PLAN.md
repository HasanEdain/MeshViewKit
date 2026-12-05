# MeshViewKit — Plan

## Version 1.0 — Read an STL and look at it

**Done when:** a host can read an ASCII or binary STL into `MeshV1` and show
it in `MeshViewV1`, with drag to orbit, zoom buttons, Home and X, Y, Z views
and an orientation gizmo, each state covered by a preview. **Status:** open.

Done so far: the package builds, its tests run, and it is on GitHub (`meshviewkit-scaffold`, `f592bfd`). It reads ASCII and binary STL into `MeshV1` (`meshviewkit-mesh`, `218b8a7`).

- [ ] `meshviewkit-view` — `MeshViewV1`, a RealityKit view of a `MeshV1`: drag to orbit, zoom in, fit and zoom out buttons, Home and X, Y, Z views, an orientation gizmo, and previews of an empty and a loaded mesh.
