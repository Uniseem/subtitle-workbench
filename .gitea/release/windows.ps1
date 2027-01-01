$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion.Major -ge 7) { $PSNativeCommandUseErrorActionPreference = $true }
$tools = 'C:\UniseemBuild'
$env:RUSTUP_HOME = "$tools\rustup"
$env:CARGO_HOME = "$tools\cargo"
$env:QT_ROOT_DIR = "$tools\Qt\6.8.2\msvc2022_64"
$node = Get-ChildItem "$tools\Node" -Directory | Sort-Object LastWriteTime -Descending | Select-Object -First 1
$ffmpeg = Get-ChildItem "$tools\ffmpeg" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
$env:Path = @($node.FullName, "$tools\Tools\node_modules\.bin", "$tools\go\bin", "$tools\Python", "$tools\Python\Scripts", "$tools\cargo\bin", "$tools\flutter\bin", "$($ffmpeg.FullName)\bin", "C:\Program Files\Git\bin", $env:Path) -join ';'
$env:CI = 'true'
$env:FLUTTER_SUPPRESS_ANALYTICS = 'true'
$env:PUB_CACHE = "$tools\pub-cache"
$env:GIT_CONFIG_COUNT = '1'
$env:GIT_CONFIG_KEY_0 = 'safe.directory'
$env:GIT_CONFIG_VALUE_0 = 'C:/UniseemBuild/flutter'
$env:RELEASE_TAG = if ($env:CI_COMMIT_TAG) { $env:CI_COMMIT_TAG } else { $env:RELEASE_TAG }
if ($env:RELEASE_TAG -notmatch '^[a-zA-Z0-9][a-zA-Z0-9_.-]{0,110}$') { throw 'Invalid RELEASE_TAG' }
$env:RUNNER_TEMP = Join-Path $env:CI_PROJECT_DIR '.job-temp'
New-Item -ItemType Directory -Force $env:RUNNER_TEMP | Out-Null
function Check-Exit { if ($LASTEXITCODE -ne 0) { throw "Command failed ($LASTEXITCODE)" } }
if (!(Get-Command node -ErrorAction SilentlyContinue)) { throw 'Windows runner requires node on PATH' }
if (!(Get-Command npm -ErrorAction SilentlyContinue)) { throw 'Windows runner requires npm on PATH' }
if (!(Get-Command ffmpeg -ErrorAction SilentlyContinue)) { throw 'Windows runner requires ffmpeg on PATH' }
New-Item -ItemType Directory -Force release-files | Out-Null
$env:CSC_IDENTITY_AUTO_DISCOVERY = 'false'
npm ci
Check-Exit
npm run test:media
Check-Exit
npm run desktop:package -- --publish never
Check-Exit
Copy-Item release/*.exe release-files/
if (-not (Get-ChildItem -File -Recurse release-files)) { throw "Missing release files" }

