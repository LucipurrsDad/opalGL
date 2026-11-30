# Session Tracker — OpalGL

## Current build stage

Standalone Qt Quick material and interactive WebGL demo work independently of FabGUI.

## What was done

- Extracted the production OpalGL core and Qt Quick component, adjusted the Qt
  shader include and rebuilt the portable QSB.
- Added moving reference lines, live optical controls, Milky, Black, and GPT
  Special presets, and a persistent user preset in the preview.
- Verified the demo and preset save/restore in Qt Quick on OpenGL and Vulkan;
  validated the shader pack's SPIR-V and confirmed the shader core matches
  FabGUI's copy. Measured 0.271–0.281 ms per 1080p draw on an RX 9070 XT.
- Prepared the standalone source, preview, and compiled shader pack for the
  initial GitHub repository.
- Added a README animation and a browser demo that compares Milky and Black
  over one moving backdrop using the current shared GLSL.

## Next steps

- Profile with other GPUs and compositor-supplied textures before desktop-wide use.
