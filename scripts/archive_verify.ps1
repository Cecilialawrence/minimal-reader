# Run static analysis and full tests, archiving raw output to docs\验证记录\<stamp>-<Topic>\
# Works in both Windows PowerShell 5.1 and pwsh 7+.
param(
  [Parameter(Mandatory = $true)][string]$Topic,
  [string]$Flutter = 'D:\flutter\bin\flutter.bat',
  [string]$Dart = 'D:\flutter\bin\cache\dart-sdk\bin\dart.exe'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$stamp = Get-Date -Format 'yyyy-MM-dd-HHmm'
$verifyName = -join ([char[]]@(0x9A8C, 0x8BC1, 0x8BB0, 0x5F55))
$verifyRoot = Join-Path (Join-Path $root 'docs') $verifyName
$dir = Join-Path $verifyRoot "$stamp-$Topic"
New-Item -ItemType Directory -Force $dir | Out-Null

$env:PUB_HOSTED_URL = 'https://pub.flutter-io.cn'
$env:FLUTTER_STORAGE_BASE_URL = 'https://storage.flutter-io.cn'

Push-Location $root
try {
  cmd /c "`"$Flutter`" analyze > `"$dir\flutter-analyze.txt`" 2>&1"
  $analyzeExit = $LASTEXITCODE
  cmd /c "`"$Flutter`" test --concurrency=1 > `"$dir\flutter-test.txt`" 2>&1"
  $testExit = $LASTEXITCODE

  $meta = @"
Topic: $Topic
Time: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
Workspace: $root
flutter analyze exit: $analyzeExit
flutter test exit: $testExit
"@
  [System.IO.File]::WriteAllText(
    (Join-Path $dir 'meta.txt'), $meta, (New-Object System.Text.UTF8Encoding($false)))

  Write-Host "Archive dir: $dir"
  Write-Host "analyze exit=$analyzeExit  test exit=$testExit"
} finally {
  Pop-Location
}
