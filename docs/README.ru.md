# ![2332's Likha Meshlet Fixes](assets/2332s-likha-meshlet-fixes.svg)

**Русский**

[English](../README.md) · [Windows x64](https://github.com/ap2332/Likha-Meshlet-Fixes/releases/latest) · Likha a5689e7 · Forward+ · Vulkan

Патч добавляет каскадные тени, туман и цвета вершин для Meshlet. Он исправляет глубину MultiMesh, зеркальную геометрию и окклюзию Hi-Z.

Распакуйте редактор Windows. Откройте в нём копию проекта. Альтернативный вариант — сборка с помощью приведённых ниже команд PowerShell. Для тестов нужны Vulkan и аппаратная растеризация.

Использованы материалы, созданные ИИ. Сохраните уведомления сторонних разработчиков.

Git · MSVC 2022 · Python 3.12 · PowerShell 7

```powershell
git clone --depth 1 --branch v4.8.likha-2026.07.18 https://github.com/shirofuji/godot_RT_WIP.git engine
.\apply.ps1 .\engine
python -m pip install scons==4.9.1
python -m SCons -C engine platform=windows target=editor arch=x86_64 debug_symbols=no optimize=speed_trace vulkan=yes d3d12=no -j4
.\verify.ps1 .\engine\bin\godot.windows.editor.x86_64.exe .\engine
```

ap2332 + Codex · [MIT-0](../LICENSE-mit-0.md) / [0BSD](../LICENSE-0bsd.md) · [Godot / Likha](../LICENSE-Likha.txt)
