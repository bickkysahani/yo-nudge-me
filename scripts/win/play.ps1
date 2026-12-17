# Usage: play.ps1 -Path sound.wav -Volume 0.5
# MediaPlayer supports volume; the SoundPlayer fallback always plays at full volume.

param(
    [Parameter(Mandatory = $true)][string]$Path,
    [double]$Volume = 0.5
)

$ErrorActionPreference = 'SilentlyContinue'
if (-not (Test-Path -LiteralPath $Path)) { exit 1 }
if ($Volume -lt 0) { $Volume = 0 }
if ($Volume -gt 1) { $Volume = 1 }

$played = $false
try {
    Add-Type -AssemblyName PresentationCore
    $player = New-Object System.Windows.Media.MediaPlayer
    $player.Open([Uri](Resolve-Path -LiteralPath $Path).Path)

    # MediaPlayer opens files asynchronously; the duration is known once it is ready.
    $deadline = (Get-Date).AddSeconds(3)
    while (-not $player.NaturalDuration.HasTimeSpan -and (Get-Date) -lt $deadline) {
        Start-Sleep -Milliseconds 50
    }

    if ($player.NaturalDuration.HasTimeSpan) {
        $player.Volume = $Volume
        $player.Play()
        $durationMs = [int]$player.NaturalDuration.TimeSpan.TotalMilliseconds + 300
        Start-Sleep -Milliseconds $durationMs
        $player.Close()
        $played = $true
    }
    else {
        $player.Close()
    }
}
catch { }

if (-not $played) {
    try {
        $fallbackPlayer = New-Object System.Media.SoundPlayer $Path
        $fallbackPlayer.PlaySync()
        $played = $true
    }
    catch { }
}
if ($played) { exit 0 } else { exit 1 }
