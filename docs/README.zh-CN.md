# ![2332's Likha Meshlet Fixes](assets/2332s-likha-meshlet-fixes.svg)

**简体中文**

[English](../README.md) · [Windows x64](https://github.com/ap2332/Likha-Meshlet-Fixes/releases/latest) · Likha a5689e7 · Forward+ · Vulkan

此补丁为 Likha 硬件 Meshlet 路径加入方向光级联阴影、体积雾及顶点色，并修复 MultiMesh 穿墙、镜像绕序和 Hi-Z 遮挡问题。

解压 Windows 版本。用编辑器打开项目副本。或者，运行以下 PowerShell 命令编译和验证。测试需要 Vulkan。请关闭软件光栅化。

含 AI 生成内容。请保留第三方声明。

Git · MSVC 2022 · Python 3.12 · PowerShell 7

```powershell
git clone --depth 1 --branch v4.8.likha-2026.07.18 https://github.com/shirofuji/godot_RT_WIP.git engine
.\apply.ps1 .\engine
python -m pip install scons==4.9.1
python -m SCons -C engine platform=windows target=editor arch=x86_64 debug_symbols=no optimize=speed_trace vulkan=yes d3d12=no -j4
.\verify.ps1 .\engine\bin\godot.windows.editor.x86_64.exe .\engine
```

ap2332 + Codex · [MIT-0](../LICENSE-mit-0.md) / [0BSD](../LICENSE-0bsd.md) · [Godot / Likha](../LICENSE-Likha.txt)
