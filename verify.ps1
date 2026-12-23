# SPDX-License-Identifier: MIT-0 OR 0BSD
param(
    [Parameter(Mandatory)][string]$Editor,
    [Parameter(Mandatory)][string]$Engine,
    [string]$Output="$PSScriptRoot/results"
)
$ErrorActionPreference='Stop'
$Editor=(Resolve-Path -LiteralPath $Editor).Path
$Engine=(Resolve-Path -LiteralPath $Engine).Path
$Output=(New-Item -ItemType Directory -Force -Path $Output).FullName
function Invoke-Check([string]$Name,[string]$Options){
    $start=[Diagnostics.ProcessStartInfo]::new()
    $start.FileName=$Editor
    $start.UseShellExecute=$false
    $start.WorkingDirectory="$PSScriptRoot/tests"
    $start.RedirectStandardOutput=$true
    $start.RedirectStandardError=$true
    $start.Arguments="--path . --rendering-driver vulkan --rendering-method forward_plus --quit-after 12000 $Options"
    $start.EnvironmentVariables['PROBE_DIR']=(New-Item -ItemType Directory -Force "$Output/$Name").FullName
    $proc=[Diagnostics.Process]::Start($start)
    $stdout=$proc.StandardOutput.ReadToEndAsync()
    $stderr=$proc.StandardError.ReadToEndAsync()
    if(!$proc.WaitForExit(120000)){
        $proc.Kill()
        throw "$Name timed out"
    }
    $log=$stdout.Result+"`n"+$stderr.Result
    [IO.File]::WriteAllText("$Output/$Name.log",$log)
    $err=($log -split "\r?\n") | Where-Object { $_ -match 'ERROR:' -and $_ -notmatch '^ERROR: 1 shaders of type Svogi\w+ were never freed' }
    if($proc.ExitCode -or $err){throw "$Name failed. See $Output/$Name.log. $err"}
    return $log
}
$code=Invoke-Check compile ('--script res://compile.gd -- "'+$Engine+'"')
if([regex]::Matches($code,'fragment bytes [1-9]').Count -ne 3){throw 'Missing shader variant'}
$depth=Invoke-Check hiz ('--script res://hiz.gd -- "'+$Engine+'"')
if([regex]::Matches($depth,'HIZ \w+ visible=').Count -ne 10){throw 'Missing Hi-Z tests'}
$reference=Invoke-Check reference '--meshlet-disable'
$patched=Invoke-Check patched '--meshlet-replace-default --meshlet-lod-diag'
foreach($log in $reference,$patched){
    if($log -notmatch 'PROBE_FAILURES 0' -or [regex]::Matches($log,'CHECK \w+ true').Count -ne 11){throw 'Incomplete visual tests'}
}
$counts=@()
$count=0
foreach($line in ($patched -split "\r?\n")){
    if($line -match '^DISTANCE '){$count=0}
    if($line -match 'instances=1 visible_meshlets=(\d+)'){$count=[int]$Matches[1]}
    if($line -match '^CHECK sphere'){$counts+=$count}
}
if($counts.Count -ne 3 -or $counts[1] -lt 1 -or $counts[1] -ge $counts[0] -or $counts[2] -ne $counts[0]){
    throw "CLOD did not recover the near cut. Counts $counts"
}
Write-Output "PASS. CLOD visible meshlets $counts. Captures and logs in $Output."
