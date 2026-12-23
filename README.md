# Likha Meshlet Fixes · 1.0.0

[繁體中文](docs/README.zh-TW.md) · [简体中文](docs/README.zh-CN.md) · [Español](docs/README.es.md) · [Deutsch](docs/README.de.md) · [日本語](docs/README.ja.md) · [한국어](docs/README.ko.md) · [Français](docs/README.fr.md) · [Português](docs/README.pt.md) · [Русский](docs/README.ru.md) · [Italiano](docs/README.it.md) · [Bahasa Indonesia](docs/README.id.md)

An independent source patch for [Godot Likha a5689e7](https://github.com/shirofuji/godot_RT_WIP/tree/a5689e7c20f04d4c2eb1e2552d3ac3b7df8b6955). It restores directional shadow reception and corrects depth ordering on the **hardware meshlet path** while retaining per-cluster LOD. Created by [ap2332](https://github.com/ap2332) and Codex with AI-generated code and documentation.

## Try it

Extract the [Windows x64 editor ZIP](https://github.com/ap2332/Likha-Meshlet-Fixes/releases/tag/v1.0.0) and open a copy of your project in the included editor. Select Vulkan and Forward+. Restart after changing these options in project.godot.

```ini
[rendering]
meshlet/enabled=true
meshlet/bake_lod_dag=true
meshlet/multimesh_lod=true
meshlet/software_raster=false
```

Use `--meshlet-disable` for comparison. Use `--meshlet-lod-diag` to see instance and visible cluster counts. Disable diagnostics before benchmarking as readback stalls the GPU.

## What changed

- Reuse the Forward+ directional light buffer and reversed-Z shadow atlas. Apply cascade selection, bias, filtered PCF, split transitions and distance fade.
- Give Mesh and MultiMesh the same depth ownership and remove the constant 0.005 depth offset. Correct mirrored triangle winding.
- Test the projected bounding sphere against all overlapping Hi-Z cells, including frustum shifts. Preserve geometry at ambiguous boundaries. Use the previous frame's corrected projection for temporal visibility.
- Respect sRGB albedo textures, linear light colors, standard vertex tint and the integrated volumetric fog texture.

| Probe | Upstream | Patched |
|---|---|---|
| Roof over ground | ![Missing shadow](docs/before-shadow1.png) | ![Shadow](docs/after-shadow1.png) |
| Green wall in front of red MultiMesh | ![Red showing through](docs/before-front.png) | ![Occluded](docs/after-front.png) |

## Build and verify

Use Git, PowerShell 7, MSVC 2022, Python 3.12 and a Vulkan GPU. Run from this directory. The script checks the exact upstream commit before applying [meshlet.patch](meshlet.patch). Start with a clean checkout.

```powershell
git clone --depth 1 --branch v4.8.likha-2026.07.18 https://github.com/shirofuji/godot_RT_WIP.git engine
.\apply.ps1 .\engine
python -m pip install scons==4.9.1
python -m SCons -C engine platform=windows target=editor arch=x86_64 debug_symbols=no optimize=speed_trace vulkan=yes d3d12=no -j4
.\verify.ps1 .\engine\bin\godot.windows.editor.x86_64.exe .\engine
```

The [Windows build workflow](https://github.com/ap2332/Likha-Meshlet-Fixes/actions/workflows/windows.yml) produces an editor artifact. Run GPU tests locally. Use `./package.ps1 -Artifact <extracted-folder>` to package the editor after testing.

On an RTX 3070 Laptop, 13 image checks passed in both patched and reference modes, including one, two and four shadow cascades, mirrored geometry, visibility changes, fog and vertex color. Ten synthetic depth cases passed on the GPU. After background DAG baking, one test sphere drew 134 → 69 → 134 visible clusters at 5 → 45 → 5 metres. Counts can differ across systems. The verifier checks the reduction and recovery and saves logs and screenshots under results.

## Scope

Tested with SDR, one view, standard opaque materials and hardware rasterization. This release does not implement positional light shadows, the software visibility-buffer shading path, arbitrary custom shader translation or full Forward+ parity. Orthographic and uncertain Hi-Z tests retain geometry conservatively. Inherited SVOGI shader cleanup and buffer warnings may appear on exit. The editor is unsigned. FSR is a [separate optional integration](https://github.com/ap2332/likha-fsr3.1).

## License

Original changes are available under [MIT-0](LICENSE-mit-0.md) or [0BSD](LICENSE-0bsd.md). The patch contains upstream context under the [Godot/Likha MIT license](LICENSE-Likha.txt). Preserve upstream and third-party attribution, including LICENSE.txt, AUTHORS.md and COPYRIGHT.txt when redistributing the editor.
