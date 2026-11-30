# OpalGL

OpalGL is a real-time refractive opal material first developed in FabGUI. It bends a live backdrop through polished edges and tints and scatters that light through mineral facets at three apparent depths. **Milky Opal** is a bright, pearlescent surface; **Black Opal** has a dark substrate with electric blue, violet, cyan, green, and occasional amber pockets.

## Live demo

From this directory, with Qt 6.5+ and Qt Quick Controls:

```bash
qml6 qt/Preview.qml
```

Moving lines pass behind the pane. Pause them with **Space** and take **Refraction** to zero to compare the straight and bent lines. The other sliders tune density, internal scattering, spectral intensity, mineral scale, and optical depth. **Automatic** follows the system appearance; switching between Milky and Black interpolates the shader parameters over 1.5 seconds.

| Preset | Appearance |
| --- | --- |
| **Milky Opal** | Pale opal with soft transmission and pastel highlights. |
| **Black Opal** | Dark opal with more saturated internal color. |
| **GPT Special** | Black Opal with stronger refraction, higher spectral intensity, smaller facets, and a brighter rim. |
| **My preset** | Save the current controls; the demo keeps this preset in `opalGL-preview.ini` under the user configuration directory. |

The exact built-in recipes are in [`qt/Presets.js`](qt/Presets.js).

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

## Performance

Measured with `EXT_disjoint_timer_query_webgl2` on an AMD Radeon RX 9070 XT (Mesa radeonsi through Chromium/ANGLE). Median of 30 timed full-pane draws at 1920×1080 per preset after four warm-up draws. The precomposed backdrop and presentation are outside the query.

| Preset | Median GPU draw |
| --- | ---: |
| Milky Opal | 0.280 ms |
| Black Opal | 0.281 ms |
| GPT Special | 0.271 ms |

OpalGL uses a single material pass and up to three backdrop reads, with no time-dependent shader state. In a static host scene, draw again only when the backdrop, bounds, or material settings change.

Derived from the OpalGL implementation in [FabGUI](https://github.com/LucipurrsDad/FabGUI). GPL-3.0; see [LICENSE](LICENSE).
