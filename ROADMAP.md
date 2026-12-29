# Roadmap

**TombRaiderLinuxLauncher** is currently in a **prototype** stage and not yet
intended for public release.

This roadmap outlines the steps toward the **0.0.1
initial release**.

---

## Core Features (Pre-0.0.1)

### Basic Functionality

- [x] Update button states appropriately based on context.
- [x] Add support for launch flags (e.g. filters and sorting options).
- [x] Implement core launching functionality for TRLE levels.
- [x] Implement basic keyboard navigation and shortcuts.
- [x] 🎮 PS Controller Script:
  - [x] Classic tank
  - [x] Generic Controller mapping
  - [x] Angular (Direction + Magnitude) State Context-Aware Left Stick
- [ ] run all the original TR core design games.

### Code Style & Linting

- [ ] Add clear, concise comments (including hover tooltips and Doxygen HTML docs).
- [ ] Ensure code passes Codacy and MISRA C++ checks without warnings.
- [ ] Maintain a consistent coding style throughout the codebase.
- [ ] Simplify and clean up complex or redundant code.

### Testing & Debugging

- [ ] Add unit tests for:
  - [ ] `GameFileTree`
  - [ ] `Path`
  - [ ] `PyRunner`
- [ ] Remove or clean up debug output/logging.
- [ ] Perform thorough testing and bug fixing.

---

## 🧪 After Initial Release

### Integration with trcustoms.org

- [ ] Fetch metadata using JSON and `libcurl`.
- [ ] Use perceptual image hashing (e.g. via `CImg`) and fuzzy string matching e.g
  ([rapidfuzz-cpp](https://github.com/rapidfuzz/rapidfuzz-cpp))

### TombDraw: DirectDraw4/Direct3D3 → OpenGL (TRLE/Tomb4)

#### Measure
- [ ] Proxy ddraw.dll that forwards to the real one and logs calls,
      render states and surface formats, like (directx-wrappers)[https://github.com/elishacloud/directx-wrappers]
      or (dxwrapper)[https://github.com/uikit0/dxwrapper]
- [ ] Test with original TRLE, TRNG and FLEP levels
- [ ] Profile against wined3d to confirm there is a problem to solve

#### Interfaces
- [ ] DirectDrawCreate, enumeration, QueryInterface
- [ ] IDirectDraw4, IDirectDrawSurface4 (Blt, Flip, Lock, Unlock)
- [ ] IDirect3D3, IDirect3DDevice3, IDirect3DViewport3, IDirect3DTexture2
- [ ] IsLost/Restore: always return DD_OK

#### Rendering
- [ ] Vertex shader: screen space + rhw → clip space (keeps perspective
      correct texturing)
- [ ] Fragment shader: texture, diffuse, specular, alpha test,
      fog from specular alpha
- [ ] Map render states to GL blend/depth state
- [ ] Streaming VBO, preserve draw order, flush on state change

#### The rest
- [ ] 2D blits (loading screens, FMV)
- [ ] Resolution, windowed/fullscreen, vsync

###  File management (in dependency order)
- [ ] Track level files (manifest with path + hash)
- [ ] Delete a level without removing save files. TRCheatWin
- [ ] Game save and configuration file backups
- [ ] Pool level files to save disk space
