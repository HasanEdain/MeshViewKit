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
each state covered by a preview. **Status:** met.

Done so far: the axes and grid reach to the edge of the view (`decide-axes-extent`, `2421195`). The axes' arithmetic: the model's placement, projection to the screen, the ruler's power-of-ten step and its labels, and which labels fit (`axes-math`, `c3e33d7`). [feature] The axes, their ticks and the X/Y grid at the model's origin, fading to the view's edge and hidden behind the model, each switched and colored by the host through `AxesStyleV1` (`axes-geometry`, `59cfc1e`). [feature] The ruler's numbers beside their axes, thinning evenly where the axis crowds and hidden where the model would cover them (`axes-labels`, `81c5e62`).

## Milestone — When the model is on screen

**Done when:** a host learns when each new mesh first reaches the screen,
with how long building it took, through `MeshViewV1`, and the same is
logged. **Status:** met.

Done so far: a host hears when each new mesh first reaches the screen, and how long building it took, through `onShown`, logged as `view.shown`, with the axes' rebuilds as `view.axesBuilt` (`meshviewkit-shown`, `5c0bb04`).

## Milestone — A faster ASCII reader

**Done when:** `STLReaderV1` reads ASCII STL at least ten times as fast as
it did (11,180 triangles took 426 ms in SCADEditor), measured on OpenSCAD's
own export, with every reading test still passing. **Status:** met in an optimized build (19×); a debug build gains 3.3×.

Done so far: ASCII STL read by scanning its UTF-8 bytes, 170 ms to 9 optimized and 427 to 128 in a debug build for OpenSCAD's 11,180-triangle export, the same lines, numbers and fields as before (`meshviewkit-ascii-speed`, `4704a8b`).

## Milestone — Pinch to zoom

**Done when:** a host can let a trackpad pinch zoom `MeshViewV1`, through an
option that is off by default, beside the zoom buttons it keeps; the
standard allows it; each state is covered by a preview. **Status:** met.

Done so far: the standard allows pinch as a host's opt-in beside the zoom buttons, after a hand check on a trackpad in `~Standards` (`standard-pinch`, `d492ebf`); [feature] `allowsPinchZoom` lets a trackpad pinch zoom from the zoom it began at, off by default, checked by hand: a drag only turns, a two-finger drag does nothing (`meshviewkit-pinch`, `52cec4a`).

## Milestone — Pan

**Done when:** a host can let a two-finger drag slide the view, through an
option that is off by default, the view turning about wherever it was slid
to, and Home and Fit bringing it back to the model's centre; each state is
covered by a preview. **Status:** met.

Done so far: [feature] `allowsPan` lets a two-finger trackpad drag slide the view, about a camera target that Home, the axis views and Fit recentre, off by default, checked by hand: one finger turns, a pinch zooms, and with it off a two-finger drag does nothing (`meshviewkit-pan`, `a6e5c79`).

## Milestone — Axes clear of the camera

**Done when:** no axis, tick or grid line is drawn near the camera, so an
axis pointing at the viewer (the Z view, say) shows as a line ending in a
point, not a slab across the model; each state is covered by a preview.
**Status:** open.

- [ ] `axes-near-clip` — cut every axis, tick and grid piece at a plane a
  fraction of the camera distance in front of the camera (about half; the
  number is checked by eye on the Z view). Today the axes reach three camera
  distances from the target, pass right by the camera, and stay opaque up to
  the near clip, so a tick or the bar beside the lens fills the view
  (SCADEditor, Z view of a 40 mm dodecahedron). The layout then depends on
  the camera's direction, so round it the way `AxesInputs` rounds the
  target, so the layout rebuilds only when the direction moves a step. Tests:
  a segment wholly behind the plane, crossing it, wholly in front, and the
  view straight down each axis.
