# ![2332's Likha Meshlet Fixes](assets/2332s-likha-meshlet-fixes.svg)

**Português**

[English](../README.md) · [Windows x64](https://github.com/ap2332/Likha-Meshlet-Fixes/releases/latest) · Likha a5689e7 · Forward+ · Vulkan

O patch adiciona sombras em cascata, neblina e cores de vértices ao Meshlet. Corrige a profundidade MultiMesh, a geometria espelhada e a oclusão Hi-Z.

Extraia o editor Windows. Abra uma cópia do projeto. Como alternativa, compile com os comandos PowerShell a seguir. Os testes exigem Vulkan e rasterização por hardware.

Inclui conteúdo gerado por IA. Preserve os avisos de terceiros.

Git · MSVC 2022 · Python 3.12 · PowerShell 7

```powershell
git clone --depth 1 --branch v4.8.likha-2026.07.18 https://github.com/shirofuji/godot_RT_WIP.git engine
.\apply.ps1 .\engine
python -m pip install scons==4.9.1
python -m SCons -C engine platform=windows target=editor arch=x86_64 debug_symbols=no optimize=speed_trace vulkan=yes d3d12=no -j4
.\verify.ps1 .\engine\bin\godot.windows.editor.x86_64.exe .\engine
```

ap2332 + Codex · [MIT-0](../LICENSE-mit-0.md) / [0BSD](../LICENSE-0bsd.md) · [Godot / Likha](../LICENSE-Likha.txt)
