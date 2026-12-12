# Shared AutoHotkey v2 discovery and verified portable provisioning.
$script:AhkPortableRoot = Join-Path $env:LOCALAPPDATA 'RichiSoft\ScrcpyManager\AutoHotkey'
function Find-AhkV2 {
    $candidates = @()
    foreach ($base in @($env:ProgramFiles,([Environment]::GetEnvironmentVariable('ProgramFiles(x86)')),(Join-Path $env:LOCALAPPDATA 'Programs'))) {
        if ($base) {
            foreach ($exe in @('AutoHotkey64.exe','AutoHotkey32.exe')) {
                $candidates += Join-Path $base "AutoHotkey\v2\$exe"
            }
        }
    }
    foreach ($exe in @('AutoHotkey64.exe','AutoHotkey32.exe')) {
        $cmd = Get-Command $exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($cmd) { $candidates += $cmd.Source }
    }
    foreach ($name in @('AutoHotkey64.exe','AutoHotkey32.exe')) {
        $candidates += Join-Path $script:AhkPortableRoot $name
    }
    foreach ($file in $candidates) {
        if ($file -and (Test-Path -LiteralPath $file -PathType Leaf)) {
            $info = (Get-Item -LiteralPath $file).VersionInfo
            if ($info.FileMajorPart -eq 2) { return $file }
        }
    }
    return $null
}
function Install-AhkPortable {
    $ErrorActionPreference = 'Stop'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $headers = @{ Accept='application/vnd.github+json'; 'User-Agent'='RichiSoft-ScrcpyManager' }
    $release = Invoke-RestMethod -Uri 'https://api.github.com/repos/AutoHotkey/AutoHotkey/releases/latest' -Headers $headers -TimeoutSec 30
    if ($release.draft -or $release.prerelease -or $release.tag_name -notmatch '^v(2\.0\.\d+)$') {
        throw 'No se encontro una publicacion estable compatible de AutoHotkey 2.0.'
    }
    $version = $release.tag_name.Substring(1)
    $name = "AutoHotkey_$version.zip"
    $asset = @($release.assets | Where-Object { $_.name -eq $name -and $_.state -eq 'uploaded' })
    if ($asset.Count -ne 1 -or $asset[0].digest -notmatch '^sha256:([a-fA-F0-9]{64})$') {
        throw 'La publicacion oficial no proporciona un SHA256 valido. Descarga cancelada.'
    }
    $expected = $asset[0].digest.Substring(7)
    $url = "https://github.com/AutoHotkey/AutoHotkey/releases/download/v$version/$name"
    if ($asset[0].browser_download_url -cne $url) { throw 'URL de descarga inesperada.' }
    $temp = Join-Path $env:TEMP ('RichiSoft-Ahk-' + [guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $temp
    try {
        $zip = Join-Path $temp $name
        Write-Host "Descargando AutoHotkey $version portable desde GitHub oficial..."
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing -TimeoutSec 120
        # Use .NET directly: works without the Get-FileHash cmdlet.
        $sha256 = [System.Security.Cryptography.SHA256]::Create()
        try {
            $stream = [System.IO.File]::OpenRead($zip)
            try {
                $actual = [BitConverter]::ToString($sha256.ComputeHash($stream)).Replace('-', '')
            } finally { $stream.Dispose() }
        } finally { $sha256.Dispose() }
        if ($actual -ne $expected) {
            throw 'SHA256 no coincide con el publicado por GitHub. Archivo rechazado.'
        }
        $extract = Join-Path $temp 'extracted'
        # Avoid depending on the PowerShell archive module as well.
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $extract)
        $exe = if ([Environment]::Is64BitOperatingSystem) { 'AutoHotkey64.exe' } else { 'AutoHotkey32.exe' }
        $binary = Join-Path $extract $exe
        if (!(Test-Path -LiteralPath $binary -PathType Leaf) -or (Get-Item -LiteralPath $binary).VersionInfo.FileMajorPart -ne 2) {
            throw 'El ZIP no contiene el ejecutable v2 esperado.'
        }
        $null = New-Item -ItemType Directory -Path $script:AhkPortableRoot -Force
        Copy-Item -LiteralPath $binary -Destination (Join-Path $script:AhkPortableRoot $exe) -Force
        Write-Host "AutoHotkey $version portable verificado y listo." -ForegroundColor Green
    } finally {
        Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
    }
}
