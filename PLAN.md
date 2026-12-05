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

- [ ] `meshviewkit-axes` — the axes, grid and ruler, drawn at the model's origin (moved and scaled with it, not at the view's centre), white by default; a reference aid, never framed: Fit frames the model alone, so axes far from it stay out of the shot. The axes and the grid reach to the edge of the view, fading with distance. Units are OpenSCAD's, unnamed: no unit is shown. The ruler steps by powers of ten with the zoom: labelled ticks every 10 units at the start, every 1 or 0.1 zoomed in, every 100 or 1000 zoomed out, with unlabelled minor ticks a tenth of that between them; it steps when the minor ticks would come closer on screen than a named minimum. The grid follows the labelled spacing. Labels are placed on screen by projecting through `OrbitCamera`'s own math (unit-tested) and drawn over the view; a label that would overlap another is skipped. The host's choices arrive as one value type, `AxesStyleV1`: the axes with their ruler, and the grid, each on or off and its color.
