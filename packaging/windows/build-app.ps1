# Packages "AoE Forever" for Windows: the lobby client as AoE Forever.exe with its own Java runtime,
# and the launcher (gpgnet4ta.exe, talauncher.exe, replayer.exe + DLLs) in app\natives\bin.
#
# Usage: packaging/windows/build-app.ps1 <launcher bin dir> <output dir>
# The client must be built first (see the windows-app job in .github/workflows/launcher.yml).
param([Parameter(Mandatory)] [string]$LauncherDir, [Parameter(Mandatory)] [string]$OutDir)
$ErrorActionPreference = 'Stop'

$repo = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$client = Join-Path $repo 'client'
$inputDir = Join-Path $client 'build\install\downlords-faf-client'
$LauncherDir = (Resolve-Path $LauncherDir).Path
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$OutDir = (Resolve-Path $OutDir).Path
$work = Join-Path ([IO.Path]::GetTempPath()) ("aoef-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $work | Out-Null

$mainJar = (Get-ChildItem $inputDir -Filter 'downlords-faf-client-*-plain.jar' | Select-Object -First 1).Name
if (-not $mainJar) { throw "client not built: $inputDir has no main jar" }
foreach ($exe in 'gpgnet4ta.exe', 'talauncher.exe', 'replayer.exe') {
  if (-not (Test-Path (Join-Path $LauncherDir $exe))) { throw "launcher build is missing $exe" }
}

$java = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME 'bin' } else { '' }
$appVersion = if ($env:APP_VERSION) { $env:APP_VERSION } else { (Get-Date).ToUniversalTime().ToString('yyyy.M.d') }

# Own jlink so bin\java.exe is kept: the client starts the ICE adapter with java.home\bin\java.exe.
$modules = (& (Join-Path $java 'java') --list-modules | ForEach-Object { ($_ -split '@')[0] } |
  Where-Object { $_ -match '^(java|jdk)\.' }) -join ','
& (Join-Path $java 'jlink') --add-modules $modules --strip-debug --no-header-files --no-man-pages --compress=2 --output "$work\runtime"
if ($LASTEXITCODE) { throw 'jlink failed' }

& (Join-Path $java 'jpackage') --type app-image --name 'AoE Forever' --dest "$work\out" `
  --input $inputDir --main-jar $mainJar --main-class com.faforever.client.Main `
  --runtime-image "$work\runtime" --app-version $appVersion --vendor 'AoE Forever' `
  --java-options '-Xmx1024m' --java-options '-XX:ConcGCThreads=1' --java-options '-XX:ParallelGCThreads=1' `
  --java-options '-XX:+UseG1GC' --java-options '-XX:+HeapDumpOnOutOfMemoryError' `
  --java-options '-javaagent:$APPDIR\webview-patch.jar' --java-options '-DnativeDir=$APPDIR\natives' `
  --java-options '-Dprism.dirtyopts=false' --java-options '-Dprism.forceGPU=true'
if ($LASTEXITCODE) { throw 'jpackage failed' }

$app = Join-Path $work 'out\AoE Forever'
$natives = Join-Path $app 'app\natives'
New-Item -ItemType Directory -Force -Path "$natives\bin" | Out-Null
Copy-Item -Recurse -Force "$LauncherDir\*" "$natives\bin\"
$ice = Join-Path $client 'build\resources\native\faf-ice-adapter.jar'
if (Test-Path $ice) { Copy-Item $ice $natives } else { Write-Warning 'faf-ice-adapter.jar not downloaded; online games will not connect' }

$zip = Join-Path $OutDir 'AoE-Forever-win-x64.zip'
Remove-Item -Force -ErrorAction SilentlyContinue $zip
Compress-Archive -Path $app -DestinationPath $zip
Write-Host "Built $zip (version $appVersion)"
