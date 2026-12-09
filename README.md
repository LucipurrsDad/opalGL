# OpalGL

OpalGL is a real-time refractive opal material first developed in FabGUI. It bends a live backdrop through polished edges and tints and scatters that light through mineral facets at three apparent depths. **Milky Opal** is a bright, pearlescent surface; **Black Opal** has a dark substrate with electric blue, violet, cyan, green, and occasional amber pockets.

## Live demo

[![Milky Opal and Black Opal bending the same moving lines, rendered by the OpalGL shader](demo/preview.webp)](https://lucipurrsdad.github.io/opalGL/demo/)

**[Open the interactive demo ↗](https://lucipurrsdad.github.io/opalGL/demo/)** · Compare Milky and Black side by side, switch the dark pane to GPT Special, or take refraction to zero to see the difference at the rim. Runs in a WebGL 2 browser.

## Qt 6 / QML integration

Include [`qt/OpalMaterial.qml`](qt/OpalMaterial.qml) and `qt/opal.frag.qsb` in the same QML directory or resource prefix. Pass one opaque texture provider per scene, shared by all panes. The demo uses a `ShaderEffectSource` whose `sourceItem` contains only the backdrop.

```qml
import QtQuick
import "qt" as Opal

// sharedBackdrop is a ShaderEffectSource (or another texture provider)
// in the same viewport.
Opal.OpalMaterial {
    x: 48; y: 64; width: 300; height: 180
    backdrop: sharedBackdrop
    backdropOrigin: Qt.point(x, y)
    mode: Opal.OpalMaterial.Night
    refractionStrength: 0.86
}
```

`backdropOrigin` is the pane's top-left in backdrop logical pixels. Set it explicitly when the coordinate spaces differ. `backdropSize` defaults to the provider's dimensions. Use `foreground` for the label color. Tune IOR, tint, density, scattering, depth, mineral scale and complexity, parallax, reflectivity, edge width and highlight, radius, or transition duration directly on the component.

Both opals also expose `grainSize` (0.5–1.5, default 1), `grainSizeRandomness` (0–1, default 0), `iridescence` (0–1, default 0.35), and `inclusions` (0–1, default 0). Grain settings change pocket size while retaining the centers and colors. `viewAngle` steers the iridescence; setting iridescence to zero keeps the underlying spectrum and mineral structure. Inclusions adds a separately seeded layer of embedded mineral chips, points, and fine needles. The Qt preview saves the four controls in its custom preset and loads earlier presets with their corresponding defaults.

For native development, run `qml6 qt/Preview.qml` with Qt 6.5+ and Qt Quick Controls. The Qt preview adds optical sliders and a saved custom preset. **Automatic** follows the system appearance, and switching between Milky and Black interpolates over 1.5 seconds. The built-in recipes are in [`qt/Presets.js`](qt/Presets.js).

The QSB includes desktop OpenGL/GL ES, Vulkan SPIR-V, Direct3D HLSL and Metal MSL. After editing [`shaders/opal.glsl`](shaders/opal.glsl) or its Qt wrapper, regenerate it with Qt Shader Tools:

```bash
qsb --qsbversion 64 --glsl '300 es,150' --hlsl 50 --msl 12 \
  -o qt/opal.frag.qsb qt/opal.frag
```

On CachyOS, `qsb` is installed under `/usr/lib/qt6/bin/`.

## WebGL 2 and other GLSL hosts

Append [`shaders/opal.glsl`](shaders/opal.glsl) to your fragment stage after a definition of `vec3 sampleOpalBackdrop(vec2 uv)`. Sample a prior opaque scene texture with linear filtering and clamp-to-edge; invert `uv.y` in the sampler if your framebuffer origin is at the bottom. For WebGL 2, emit `#version 300 es` and `precision highp float;` first. Then call:

```glsl
vec4 opal = shadeOpal(localPx, halfPanePx, radiusPx, backdropPx, backdropSizePx,
    OpalMaterial(tintAndNight, optics, mineral, surface));
```

The four `vec4` fields are documented at the top of the core. All geometry is in logical pixels, y down. `opal` has straight alpha; use straight-alpha blending or premultiply `opal.rgb` for a premultiplied host. Keep the backdrop separate from the render target. The same contract applies to offscreen OpenGL and Vulkan hosts. Sampling actual windows or wallpaper outside the application requires a compositor-supplied texture.

The extended overload takes two more arguments: `vec4(grainSize, grainSizeRandomness, iridescence, inclusions)` and `viewAngle`. The original overload keeps the default gemstone values.

## Performance

Measured with `EXT_disjoint_timer_query_webgl2` on an AMD Radeon RX 9070 XT (Mesa radeonsi through Chromium/ANGLE). Median of 30 timed full-pane draws at 1920×1080 per preset after four warm-up draws. The precomposed backdrop and presentation are outside the query.

| Preset | Median GPU draw |
| --- | ---: |
| Milky Opal | 0.280 ms |
| Black Opal | 0.281 ms |
| GPT Special | 0.271 ms |

OpalGL uses a single material pass and up to three backdrop reads, with no time-dependent shader state. In a static host scene, draw again only when the backdrop, bounds, or material settings change.

Derived from the OpalGL implementation in [FabGUI](https://github.com/LucipurrsDad/FabGUI). AGPL-3.0-or-later; see [LICENSE](LICENSE). Versions published before December 8, 2026 were released under GPL-3.0.
