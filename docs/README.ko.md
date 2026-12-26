# ![2332's Likha Meshlet Fixes](assets/2332s-likha-meshlet-fixes.svg)

**한국어**

[English](../README.md) · [Windows x64](https://github.com/ap2332/Likha-Meshlet-Fixes/releases/latest) · Likha a5689e7 · Forward+ · Vulkan

이 패치는 Meshlet에 캐스케이드 그림자, 안개 및 정점 색상을 추가합니다. MultiMesh 깊이, 반전된 기하 구조 및 Hi-Z 가림을 수정합니다.

Windows 편집기의 압축을 푸세요. 편집기에서 프로젝트 사본을 여세요. 또는 아래 PowerShell 명령으로 빌드하세요. 테스트에는 Vulkan과 하드웨어 래스터화가 필요합니다.

AI 생성 콘텐츠가 포함되어 있습니다. 제삼자 고지를 유지하세요.

Git · MSVC 2022 · Python 3.12 · PowerShell 7

```powershell
git clone --depth 1 --branch v4.8.likha-2026.07.18 https://github.com/shirofuji/godot_RT_WIP.git engine
.\apply.ps1 .\engine
python -m pip install scons==4.9.1
python -m SCons -C engine platform=windows target=editor arch=x86_64 debug_symbols=no optimize=speed_trace vulkan=yes d3d12=no -j4
.\verify.ps1 .\engine\bin\godot.windows.editor.x86_64.exe .\engine
```

ap2332 + Codex · [MIT-0](../LICENSE-mit-0.md) / [0BSD](../LICENSE-0bsd.md) · [Godot / Likha](../LICENSE-Likha.txt)
