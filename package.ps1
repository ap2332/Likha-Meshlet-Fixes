# SPDX-License-Identifier: MIT-0 OR 0BSD
param([Parameter(Mandatory)][string]$Artifact,[string]$Output="$PSScriptRoot/results")
$ErrorActionPreference='Stop'
$Artifact=(Resolve-Path $Artifact).Path
$Output=(New-Item -ItemType Directory -Force -Path $Output).FullName
$dir=New-Item -ItemType Directory -Path "$Output/stage-$([guid]::NewGuid())"
$archive="$Output/Likha-Meshlet-Fixes-1.0.0-Windows-x64.zip"
foreach($file in 'LICENSE.txt','COPYRIGHT.txt','AUTHORS.md','bin/godot.windows.editor.x86_64.exe'){
    Copy-Item -LiteralPath "$Artifact/$file" -Destination $dir.FullName
}
foreach($file in 'LICENSE-0bsd.md','LICENSE-mit-0.md','README.md','LICENSE-Likha.txt','apply.ps1','meshlet.patch','verify.ps1','docs'){
    Copy-Item -LiteralPath "$PSScriptRoot/$file" -Destination $dir.FullName -Recurse
}
$tests=New-Item -ItemType Directory "$($dir.FullName)/tests"
foreach($file in 'project.godot','compile.gd','hiz.gd','probe.gd','probe.tscn'){
    Copy-Item -LiteralPath "$PSScriptRoot/tests/$file" -Destination $tests.FullName
}
Compress-Archive -Path "$($dir.FullName)/*" -DestinationPath $archive -Force
Get-FileHash -LiteralPath $archive
