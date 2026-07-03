# Bewerbungs-Assistent - Installer (Windows PowerShell)
# Installiert den Skill + browser-harness. Aufruf:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1 [claude|codex]
param([string]$Target = "claude")
$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

switch ($Target) {
  "claude" { $SkillsDir = Join-Path $env:USERPROFILE ".claude\skills" }
  "codex"  {
    $base = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE ".codex" }
    $SkillsDir = Join-Path $base "skills"
  }
  default  { Write-Host "Verwendung: .\install.ps1 [claude|codex]"; exit 1 }
}

$dest = Join-Path $SkillsDir "bewerbung"
Write-Host "==> Skill nach $dest kopieren"
New-Item -ItemType Directory -Force -Path (Join-Path $dest "templates") | Out-Null
Copy-Item "$ScriptDir\*.md" $dest -Force
Copy-Item "$ScriptDir\attach_draft.py" $dest -Force
Copy-Item "$ScriptDir\templates\anschreiben.html" (Join-Path $dest "templates") -Force
Write-Host "    Skill installiert."

Write-Host "==> browser-harness (fuer Portal-Bewerbungen)"
if (Get-Command browser-harness -ErrorAction SilentlyContinue) {
  Write-Host "    bereits installiert."
} elseif (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Write-Host "    !! git fehlt. Bitte git installieren und erneut ausfuehren (browser-harness ist nur fuer Portale noetig)."
} else {
  $bh = Join-Path $env:USERPROFILE "Developer\browser-harness"
  if (-not (Test-Path (Join-Path $bh ".git"))) {
    New-Item -ItemType Directory -Force -Path (Split-Path $bh) | Out-Null
    git clone --depth 1 https://github.com/browser-use/browser-harness $bh
  }
  Push-Location $bh
  try {
    if (Get-Command uv -ErrorAction SilentlyContinue)        { uv tool install -e . }
    elseif (Get-Command pipx -ErrorAction SilentlyContinue)  { pipx install -e . }
    elseif (Get-Command pip -ErrorAction SilentlyContinue)   { pip install -e . }
    else { Write-Host "    !! weder uv, pipx noch pip gefunden - browser-harness nicht installiert." }
  } finally { Pop-Location }
  if (Get-Command browser-harness -ErrorAction SilentlyContinue) { Write-Host "    installiert nach $bh" }
}

Write-Host ""
Write-Host "============================================================"
Write-Host "FERTIG. Noch die einmaligen Schritte (Details: INSTALL.md):"
Write-Host "1) Gmail-Connector in claude.ai aktivieren (Einstellungen -> Connectors -> Gmail)."
Write-Host "2) Fuer Portale/Anhaenge: Chrome oeffnen, chrome://inspect/#remote-debugging,"
Write-Host "   'Allow remote debugging for this browser instance' anhaken, Popup mit Allow bestaetigen."
Write-Host "3) Optional (headless-Anhaenge): Gmail App-Passwort, GMAIL_ADDRESS + GMAIL_APP_PASSWORD setzen."
Write-Host ""
Write-Host "Dann in Claude Code / Codex:  /bewerbung"
Write-Host "============================================================"
