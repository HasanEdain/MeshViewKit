# MeshViewKit — Engineering constraints

- **Every push builds in Release first** (`swift build -c release`), beside
  the tests. **Why:** `#Preview` blocks compile in Release too, and a
  Debug-only type they used (`PreviewMeshes`) broke every Release build of
  the kit and of SCADEditor, its host, unseen because day-to-day builds and
  tests are Debug.
