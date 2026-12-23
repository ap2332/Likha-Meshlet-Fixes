# Likha Meshlet Fixes · Español

[English](../README.md) · [Windows x64](https://github.com/ap2332/Likha-Meshlet-Fixes/releases/latest) · Likha a5689e7 · Forward+ · Vulkan

Sombras en cascada, niebla y color de vértices para Meshlet. Corrige la profundidad de MultiMesh, los reflejos geométricos y la oclusión Hi-Z. Descomprime el editor de Windows y abre una copia del proyecto o compila con estos comandos de PowerShell. Las pruebas requieren Vulkan y rasterización por hardware. Incluye contenido generado por IA. Conserva los avisos de terceros.

Git · MSVC 2022 · Python 3.12 · PowerShell 7

```powershell
git clone --depth 1 --branch v4.8.likha-2026.07.18 https://github.com/shirofuji/godot_RT_WIP.git engine
.\apply.ps1 .\engine
python -m pip install scons==4.9.1
python -m SCons -C engine platform=windows target=editor arch=x86_64 debug_symbols=no optimize=speed_trace vulkan=yes d3d12=no -j4
.\verify.ps1 .\engine\bin\godot.windows.editor.x86_64.exe .\engine
```

ap2332 + Codex · [MIT-0](../LICENSE-mit-0.md) / [0BSD](../LICENSE-0bsd.md) · [Godot / Likha](../LICENSE-Likha.txt)
