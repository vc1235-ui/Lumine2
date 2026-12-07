# Start the Lumine 2 server on this 16 GB card: localhost only, 32K context, embedding table in system RAM.
# Usage: powershell -ExecutionPolicy Bypass -File E:\Lumine2\start-server.ps1 [-Port 8000] [-MaxLen 32768] [-EmbedOnGpu] [extra server args]
# Measured 2026-12-08 with the game closed: about 11.4 GB of the 16 GB card this way, 13.2 GB with -EmbedOnGpu, same speed.
# Close the game first: beside the 13.2 GB variant the game (about 5 GB) pushed several GB into system memory
# and a turn took 2-50 s instead of 0.2 s.
# Everything here is named-only, so "--flag value" pairs are never mistaken for -Port or the model path.
[CmdletBinding(PositionalBinding = $false)]
param(
    [ValidateRange(1, 65535)][int]$Port = 8000,
    [int]$MaxLen = 32768,
    [switch]$EmbedOnGpu,
    [string]$ModelPath = 'E:\Lumine2-models\Lumine2',
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$ServerArgs = @()
)
$ErrorActionPreference = 'Stop'
# The server has no command-line flag for context capacity; it only reads MAX_LEN from the environment.
$env:MAX_LEN = "$MaxLen"
# PINNED_EMBED_OFFLOAD keeps embed_tokens in pinned host RAM: 2 GB of VRAM saved, no measured speed cost on this card.
if (-not $EmbedOnGpu -and -not $env:PINNED_EMBED_OFFLOAD) { $env:PINNED_EMBED_OFFLOAD = '1' }
& (Join-Path $PSScriptRoot 'server\start.ps1') -ModelPath $ModelPath -ServerHost 127.0.0.1 -Port $Port @ServerArgs
