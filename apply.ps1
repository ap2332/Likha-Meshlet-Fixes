param([Parameter(Mandatory)][string]$Engine)
$ErrorActionPreference='Stop'
$pin='a5689e7c20f04d4c2eb1e2552d3ac3b7df8b6955'
if((git -C $Engine rev-parse HEAD) -ne $pin){throw "Expected Likha $pin"}
$patch=Join-Path $PSScriptRoot 'meshlet.patch'
git -C $Engine apply --check $patch
if($LASTEXITCODE){throw 'Patch conflict or already applied'}
git -C $Engine apply $patch
if($LASTEXITCODE){throw 'Application failed'}
