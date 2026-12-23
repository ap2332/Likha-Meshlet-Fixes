# Likha Meshlet Fixes · 繁體中文

[English](../README.md) · [Windows x64](https://github.com/ap2332/Likha-Meshlet-Fixes/releases/latest) · Likha a5689e7 · Forward+ · Vulkan

為 Likha 的硬體 Meshlet 路徑加入方向光級聯陰影、體積霧與標準材質頂點色，修正 MultiMesh 穿牆、鏡像繞序和 Hi-Z 遮擋。請下載 Windows 壓縮檔，解壓後以內附編輯器開啟專案副本。手動編譯請在 PowerShell 依序執行下列命令。最後一步需 Vulkan 顯示卡。僅測試硬體光柵化，請停用軟體光柵化。含 AI 生成內容，散布引擎時須保留上游及第三方聲明。

Git · MSVC 2022 · Python 3.12 · PowerShell 7

```powershell
git clone --depth 1 --branch v4.8.likha-2026.07.18 https://github.com/shirofuji/godot_RT_WIP.git engine
.\apply.ps1 .\engine
python -m pip install scons==4.9.1
python -m SCons -C engine platform=windows target=editor arch=x86_64 debug_symbols=no optimize=speed_trace vulkan=yes d3d12=no -j4
.\verify.ps1 .\engine\bin\godot.windows.editor.x86_64.exe .\engine
```

ap2332 + Codex · [MIT-0](../LICENSE-mit-0.md) / [0BSD](../LICENSE-0bsd.md) · [Godot / Likha](../LICENSE-Likha.txt)
