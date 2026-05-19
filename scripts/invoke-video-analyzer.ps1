param(
  [Parameter(Mandatory = $true)]
  [string]$VideoPath,

  [string]$ModelPath,

  [string]$TranscriptPath,

  [string]$OutputDir = ".\peepshow-output",
  [double]$Fps = 0.3,
  [int]$MaxFrames = 50,
  [string]$Language = "zh"
)

$ErrorActionPreference = "Stop"

$peepshowCli = "C:\Program Files\nodejs\node_modules\peepshow\dist\cli.js"
$whisperDir = "D:\app\whisper-bin-x64"
$ffmpegDir = "D:\app\index-tts-20\wzf310\ffmpeg\bin"

if (-not (Test-Path -LiteralPath $VideoPath)) {
  throw "Video not found: $VideoPath"
}

if (-not (Test-Path -LiteralPath $peepshowCli)) {
  throw "peepshow cli not found: $peepshowCli"
}

if (-not (Test-Path -LiteralPath (Join-Path $whisperDir "whisper-cli.exe"))) {
  throw "whisper-cli.exe not found under: $whisperDir"
}

if (-not (Test-Path -LiteralPath (Join-Path $ffmpegDir "ffmpeg.exe"))) {
  throw "ffmpeg.exe not found under: $ffmpegDir"
}

if (-not (Test-Path -LiteralPath (Join-Path $ffmpegDir "ffprobe.exe"))) {
  throw "ffprobe.exe not found under: $ffmpegDir"
}

$useExistingTranscript = $false

if ($TranscriptPath) {
  if (-not (Test-Path -LiteralPath $TranscriptPath)) {
    throw "Transcript not found: $TranscriptPath"
  }
  $useExistingTranscript = $true
} elseif (-not $ModelPath) {
  throw "Either ModelPath or TranscriptPath is required."
}

if ($ModelPath -and -not (Test-Path -LiteralPath $ModelPath)) {
  throw "Model not found: $ModelPath"
}

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$env:Path = "$whisperDir;$ffmpegDir;$env:Path"
$env:PEEPSHOW_TRANSCRIBE_LANGUAGE = $Language
$env:PEEPSHOW_WHISPER_CPP = (Join-Path $whisperDir "whisper-cli.exe")
$env:PEEPSHOW_CLIENT = "codex"

if (-not $useExistingTranscript) {
  $env:PEEPSHOW_TRANSCRIBE = "whisper-cpp"
  $env:PEEPSHOW_TRANSCRIBE_MODEL = [System.IO.Path]::GetFileNameWithoutExtension($ModelPath)
  $env:PEEPSHOW_WHISPER_MODEL_DIR = [System.IO.Path]::GetDirectoryName((Resolve-Path -LiteralPath $ModelPath))
}

Write-Host "Running peepshow with:"
Write-Host "  Video:   $VideoPath"
if ($useExistingTranscript) {
  Write-Host "  Transcript: $TranscriptPath"
} else {
  Write-Host "  Model:   $ModelPath"
}
Write-Host "  Output:  $OutputDir"
Write-Host "  FPS:     $Fps"
Write-Host "  Max:     $MaxFrames"
Write-Host "  Lang:    $Language"

if ($useExistingTranscript) {
  node $peepshowCli $VideoPath `
    --fps $Fps `
    --max $MaxFrames `
    --width 1280 `
    --no-transcribe `
    --emit json `
    --output $OutputDir

  $targetTranscript = Join-Path $OutputDir (([System.IO.Path]::GetFileNameWithoutExtension($VideoPath)) + "_transcript.txt")
  Copy-Item -LiteralPath $TranscriptPath -Destination $targetTranscript -Force
  Write-Host "Copied transcript to: $targetTranscript"
} else {
  node $peepshowCli $VideoPath `
    --fps $Fps `
    --max $MaxFrames `
    --width 1280 `
    --transcribe whisper-cpp `
    --no-gpu `
    --emit json `
    --output $OutputDir
}
