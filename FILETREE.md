# File tree

```text
opalGL/
├── FILETREE.md           Project layout
├── LICENSE               GNU Affero GPL v3
├── README.md             Demo, host integration, and measured GPU cost
├── SESSION.md            Extraction and validation notes
├── demo/
│   ├── index.html        Interactive side-by-side WebGL demo
│   ├── preview.webp      Six-second animated capture embedded in the README
│   └── showcase.js       Backdrop, shader host, playback, and WebGL fallback
├── qt/
│   ├── OpalMaterial.qml  Reusable Qt Quick pane with interpolated variants
│   ├── Presets.js        Milky, Black, and GPT Special recipes
│   ├── Preview.qml       Moving reference lines, optical controls, and saved preset
│   ├── opal.frag          Qt fragment stage and texture bindings
│   └── opal.frag.qsb      Compiled Qt shader pack
└── shaders/
    └── opal.glsl          Shared GPU material implementation
```
