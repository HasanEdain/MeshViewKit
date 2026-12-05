# MeshViewKit — Plan

## Milestone — Read an STL and look at it

**Done when:** a host can read an ASCII or binary STL into `MeshV1` and show
it in `MeshViewV1`, with drag to orbit, zoom buttons, Home and X, Y, Z views
and an orientation gizmo, each state covered by a preview. **Status:** met.

Done so far: the package builds, its tests run, and it is on GitHub (`meshviewkit-scaffold`, `f592bfd`). It reads ASCII and binary STL into `MeshV1` (`meshviewkit-mesh`, `218b8a7`). `MeshViewV1` shows it: drag to orbit, zoom buttons, Home and exact X, Y, Z views, a gizmo (`meshviewkit-view`, `f48e82d`).


## Milestone — Axes, grid and ruler

**Done when:** `MeshViewV1` can show, in the model's own coordinates, the X,
Y and Z axes with arrows and a ruler of ticks along them whose spacing follows
the zoom, and a grid on the X/Y plane; the axes with their ruler, and the
grid, each shown or hidden and colored as the host says, each state covered
by a preview. **Status:** open.

Done so far: the axes and grid reach to the edge of the view (`decide-axes-extent`, `2421195`).

- [ ] `axes-math` — the axes' arithmetic as `nonisolated` values, unit-tested: projecting a model point to the screen through `OrbitCamera`'s own math and the model's transform; the model units per screen point at the camera's target; the ruler's step, a power of ten that suits the zoom (labelled ticks every 1, 10 or 100 units, say, as the model's size on screen calls for, unlabelled minor ticks a tenth of that between them), stepping when the minor ticks would come closer on screen than a named minimum; and which labels to skip because they would overlap another. Units are OpenSCAD's, unnamed: no unit is shown.
- [ ] `axes-geometry` — `AxesStyleV1` (public): the axes with their ruler, and the grid, each on or off and its color, white by default, passed to `MeshViewV1` with a default so hosts compile unchanged. The model and the axes share one parent carrying the model's transform, so the axes sit at the model's origin, moved and scaled with it, not at the view's centre; a reference aid, never framed: Fit frames the model alone. The axes with their arrows, the ticks, and the grid on X/Y at the labelled spacing from `axes-math` are thin quads drawn with depth, so the model hides what is behind it. They reach to the edge of the view, fading with distance by opacity bands: each line cut into segments, each segment one of a few transparent unlit materials chosen per face; no shader. The mesh is rebuilt when the zoom or the step changes, never per frame of an orbit.
- [ ] `axes-labels` — the ruler's labels, placed by `axes-math`'s projection and drawn over the view, always on top, overlapping ones skipped; previews of every state: axes only, grid only, both, a host color, zoomed in, zoomed out, and a model far from the origin.
