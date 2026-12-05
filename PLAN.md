# MeshViewKit — Plan

## Milestone — Read an STL and look at it

**Done when:** a host can read an ASCII or binary STL into `MeshV1` and show
it in `MeshViewV1`, with drag to orbit, zoom buttons, Home and X, Y, Z views
and an orientation gizmo, each state covered by a preview. **Status:** met.

Done so far: the package builds, its tests run, and it is on GitHub (`meshviewkit-scaffold`, `f592bfd`). It reads ASCII and binary STL into `MeshV1` (`meshviewkit-mesh`, `218b8a7`). `MeshViewV1` shows it: drag to orbit, zoom buttons, Home and exact X, Y, Z views, a gizmo (`meshviewkit-view`, `f48e82d`).


## Milestone — Axes, grid and ruler

**Done when:** `MeshViewV1` can show, in the model's own coordinates, the X,
Y and Z axes, plain lines with no arrowheads, and a ruler of ticks along them
whose spacing follows the zoom, and a grid on the X/Y plane; the axes with
their ruler, and the grid, each shown or hidden and colored as the host says,
each state covered by a preview. **Status:** open.

Done so far: the axes and grid reach to the edge of the view (`decide-axes-extent`, `2421195`). The axes' arithmetic: the model's placement, projection to the screen, the ruler's power-of-ten step and its labels, and which labels fit (`axes-math`, `c3e33d7`). [feature] The axes, their ticks and the X/Y grid at the model's origin, fading to the view's edge and hidden behind the model, each switched and colored by the host through `AxesStyleV1` (`axes-geometry`, `59cfc1e`).

- [ ] `axes-labels` — the ruler's labels, placed by `axes-math`'s projection and drawn over the view, always on top, overlapping ones skipped; previews of the states left: zoomed in, zoomed out, and a model far from the origin.
