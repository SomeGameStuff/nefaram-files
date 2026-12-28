[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Mo2Root,
    [ValidateSet('Start','QuietNotifications','AdventuringXp','Practice')][string[]]$Module = @('Start','QuietNotifications','AdventuringXp'),
    [string]$OutputDirectory = (Join-Path $PSScriptRoot 'ready'),
    [string]$LevelUpMoviePath
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $Mo2Root).Path
if (!(Test-Path -LiteralPath (Join-Path $root 'ModOrganizer.ini') -PathType Leaf) -or
    !(Test-Path -LiteralPath (Join-Path $root 'mods') -PathType Container)) {
    throw 'Choose the portable NEFARAM folder containing ModOrganizer.ini.'
}

function Get-Sha256([byte[]]$bytes) {
    $hash = [Security.Cryptography.SHA256]::Create()
    try {
        return [BitConverter]::ToString($hash.ComputeHash($bytes)).Replace('-', '').ToLowerInvariant()
    } finally {
        $hash.Dispose()
    }
}

$recipes = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'local-addons.json') -Raw | ConvertFrom-Json
$names = @{
    Start = 'Actually Hard Mode - Starting Conditions'
    QuietNotifications = 'Actually Hard Mode - Quiet SL Survival'
    AdventuringXp = 'Actually Hard Mode - Direct XP'
    Practice = 'Actually Hard Mode - ORD Practice'
}
[IO.Directory]::CreateDirectory($OutputDirectory) | Out-Null
$outputRoot = (Resolve-Path -LiteralPath $OutputDirectory).Path

foreach ($name in ($Module | Select-Object -Unique)) {
    $archive = Join-Path $outputRoot ($names[$name] + '.zip')
    if (Test-Path -LiteralPath $archive) { throw "Archive already exists: $archive" }
    if ($name -eq 'Practice') {
        if (!$LevelUpMoviePath -or !(Test-Path -LiteralPath $LevelUpMoviePath -PathType Leaf)) {
            throw 'Provide the LevelUpMenu.swf extracted from your installed SkyUI_SE.bsa.'
        }
        if ((Get-FileHash -LiteralPath $LevelUpMoviePath).Hash -ne '755D51025A56B078094863286C078D9AB69273798838433005DA3090587C6C6B') {
            throw 'The SkyUI movie does not match the tested build.'
        }
    }

    $stage = Join-Path $outputRoot ('.stage-' + [guid]::NewGuid().ToString('N'))
    [IO.Directory]::CreateDirectory($stage) | Out-Null
    try {
        $seed = Join-Path $PSScriptRoot "Seed\$name"
        if (Test-Path -LiteralPath $seed -PathType Container) {
            Get-ChildItem -LiteralPath $seed | Copy-Item -Destination $stage -Recurse
        }
        if ($name -eq 'Practice') {
            $interface = Join-Path $stage 'Interface'
            [IO.Directory]::CreateDirectory($interface) | Out-Null
            [IO.File]::Copy((Resolve-Path -LiteralPath $LevelUpMoviePath).Path, (Join-Path $interface 'levelupmenu.swf'))
        } else {
            $recipe = $recipes.$name
            $input = Join-Path (Join-Path $root 'mods') $recipe.input
            $bytes = [IO.File]::ReadAllBytes($input)
            if ((Get-Sha256 $bytes) -ne $recipe.input_sha256) {
                throw "Different dependency version: $input"
            }
            $out = [IO.MemoryStream]::new()
            try {
                foreach ($operation in $recipe.ops) {
                    if ($null -ne $operation.bytes) {
                        $fragment = [Convert]::FromBase64String($operation.bytes)
                        $out.Write($fragment, 0, $fragment.Length)
                    } else {
                        $out.Write($bytes, $operation.offset, $operation.length)
                    }
                }
                $rebuilt = $out.ToArray()
            } finally {
                $out.Dispose()
            }
            if ($rebuilt.Length -ne $recipe.output_length -or (Get-Sha256 $rebuilt) -ne $recipe.output_sha256) {
                throw "Local patch verification failed: $name"
            }
            $scripts = Join-Path $stage 'Scripts'
            [IO.Directory]::CreateDirectory($scripts) | Out-Null
            [IO.File]::WriteAllBytes((Join-Path $scripts $recipe.output), $rebuilt)
        }
        Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $archive -ErrorAction Stop
        Write-Host "Prepared $archive"
    } finally {
        $stageFull = (Resolve-Path -LiteralPath $stage).Path
        if ($stageFull.StartsWith($outputRoot.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) {
            Remove-Item -LiteralPath $stageFull -Recurse -Force
        }
    }
}
