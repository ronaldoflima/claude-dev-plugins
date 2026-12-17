#Requires -Version 7.0
param(
    [ValidateSet('Install','Status','RemoveStartup')]
    [string]$Action = 'Install',
    [switch]$Startup,
    [string]$Archive
)
$ErrorActionPreference = 'Stop'
if (!$IsWindows -or ![Environment]::Is64BitOperatingSystem) { throw 'Requires 64-bit Windows.' }
$dir = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'claude-dev-plugins/windows-abnt2-keys'
$exe = Join-Path $dir 'AutoHotkey64-2.0.34.exe'
$script = Join-Path $dir 'mx-keys.ahk'
$link = Join-Path ([Environment]::GetFolderPath('Startup')) 'MX Keys ABNT2.lnk'
$arguments = '"{0}" --global AltGr' -f $script
$shell = New-Object -ComObject WScript.Shell
function Test-MxStartup {
    if (!(Test-Path -LiteralPath $link)) { return $false }
    $shortcut = $shell.CreateShortcut($link)
    if ($shortcut.TargetPath -ne $exe -or $shortcut.Arguments -ne $arguments) {
        throw "Unrelated shortcut at $link."
    }
    return $true
}
$enabled = Test-MxStartup
if ($Action -eq 'Status') {
    [pscustomobject]@{Startup=$enabled; Executable=$exe; Script=$script; Installed=((Test-Path $exe) -and (Test-Path $script))}
    return
}
if ($Action -eq 'RemoveStartup') {
    if ($enabled) { Remove-Item -LiteralPath $link }
    return
}
if ('0416:00010416' -notin (Get-WinUserLanguageList).InputMethodTips) {
    throw 'Add Portuguese (Brazil ABNT2) in Windows language settings first.'
}
$sha = 'A7E5459AFF855ADB13A82243921C3D19AC773F2B531CE0BCB0EEACD82E20EE41'
$source = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../assets/mx-keys.ahk')).Path
if (!$Archive) {
    throw 'Provide -Archive with the official AutoHotkey_2.0.34.zip path.'
}
$zip = (Resolve-Path -LiteralPath $Archive).Path
if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne $sha) { throw 'Unexpected AutoHotkey archive hash.' }
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$package = [IO.Compression.ZipFile]::OpenRead($zip)
try {
    $entry = $package.GetEntry('AutoHotkey64.exe')
    $stream = $entry.Open()
    try { $hash = (Get-FileHash -InputStream $stream).Hash } finally { $stream.Dispose() }
    if (!(Test-Path -LiteralPath $exe)) {
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $exe)
    }
    if ((Get-FileHash $exe).Hash -ne $hash) { throw "Unexpected executable at $exe" }
} finally { $package.Dispose() }
$check = Start-Process -FilePath $exe -ArgumentList ('/ErrorStdOut "{0}" --check' -f $source) -NoNewWindow -Wait -PassThru
if ($check.ExitCode -ne 0) { throw 'AutoHotkey check failed.' }
Copy-Item -LiteralPath $source -Destination $script -Force
if ($Startup) {
    $shortcut = $shell.CreateShortcut($link)
    $shortcut.TargetPath = $exe
    $shortcut.WorkingDirectory = $dir
    $shortcut.Arguments = $arguments
    $shortcut.Save()
    if (!(Test-MxStartup)) { throw 'Startup verification failed.' }
    Write-Output "Login shortcut verified: $link"
}
Write-Output "Start manually after exiting any previous instance: & '$exe' '$script' --global AltGr"
