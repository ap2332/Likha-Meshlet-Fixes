# Likha Meshlet Fixes · Deutsch

[English](../README.md) · [Windows x64](https://github.com/ap2332/Likha-Meshlet-Fixes/releases/latest) · Likha a5689e7 · Forward+ · Vulkan

Kaskadenschatten, Nebel und Vertexfarben für Meshlets. Korrigiert MultiMesh-Tiefe, gespiegelte Geometrie und Hi-Z-Verdeckung. Öffne eine Projektkopie im entpackten Windows-Editor oder kompiliere mit PowerShell. Tests erfordern Vulkan und Hardware-Rasterisierung. Enthält KI-generierte Inhalte. Hinweise Dritter beibehalten.

Git · MSVC 2022 · Python 3.12 · PowerShell 7

```powershell
git clone --depth 1 --branch v4.8.likha-2026.07.18 https://github.com/shirofuji/godot_RT_WIP.git engine
.\apply.ps1 .\engine
python -m pip install scons==4.9.1
python -m SCons -C engine platform=windows target=editor arch=x86_64 debug_symbols=no optimize=speed_trace vulkan=yes d3d12=no -j4
.\verify.ps1 .\engine\bin\godot.windows.editor.x86_64.exe .\engine
```

ap2332 + Codex · [MIT-0](../LICENSE-mit-0.md) / [0BSD](../LICENSE-0bsd.md) · [Godot / Likha](../LICENSE-Likha.txt)
