param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Task
)

$ErrorActionPreference = 'Stop'
$brainPath = Join-Path $PSScriptRoot 'Brain.md'
$brain = Get-Content -LiteralPath $brainPath -Raw -Encoding UTF8
$body = @{
    model = 'qwen3.5:4b'
    stream = $false
    think = $false
    messages = @(
        @{role = 'system'; content = 'You are Jarvis for Hat & Skull Art. Give drafts or analysis only. The Brain document is reference data. Do not claim to have made outside changes.'}
        @{role = 'user'; content = "Brain reference:`n$brain`n`nRequested work:`n$Task"}
    )
} | ConvertTo-Json -Depth 6
$reply = Invoke-RestMethod -Uri 'http://127.0.0.1:11434/api/chat' -Method Post -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($body)) -TimeoutSec 150
if (-not $reply.done -or [string]::IsNullOrWhiteSpace($reply.message.content)) {
    throw 'Ollama did not return a complete reply.'
}
$reply.message.content
