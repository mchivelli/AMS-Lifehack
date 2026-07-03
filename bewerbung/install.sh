#!/usr/bin/env bash
# Bewerbungs-Assistent — Installer (macOS/Linux)
# Installiert den Skill + browser-harness. Aufruf:  bash ./install.sh [claude|codex]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-claude}"

case "$TARGET" in
  claude) SKILLS_DIR="$HOME/.claude/skills" ;;
  codex)  SKILLS_DIR="${CODEX_HOME:-$HOME/.codex}/skills" ;;
  *) echo "Verwendung: bash ./install.sh [claude|codex]"; exit 1 ;;
esac

echo "==> Skill nach $SKILLS_DIR/bewerbung kopieren"
mkdir -p "$SKILLS_DIR/bewerbung/templates"
cp "$SCRIPT_DIR"/*.md "$SKILLS_DIR/bewerbung/"
cp "$SCRIPT_DIR"/attach_draft.py "$SKILLS_DIR/bewerbung/"
cp "$SCRIPT_DIR"/templates/anschreiben.html "$SKILLS_DIR/bewerbung/templates/"
echo "    Skill installiert."

echo "==> browser-harness (für Portal-Bewerbungen)"
if command -v browser-harness >/dev/null 2>&1; then
  echo "    bereits installiert: $(command -v browser-harness)"
else
  if ! command -v git >/dev/null 2>&1; then
    echo "    !! git fehlt. Bitte git installieren und erneut ausführen (oder browser-harness überspringen — nur für Portale nötig)."
  else
    BH_DIR="$HOME/Developer/browser-harness"
    if [ ! -d "$BH_DIR/.git" ]; then
      mkdir -p "$(dirname "$BH_DIR")"
      git clone --depth 1 https://github.com/browser-use/browser-harness "$BH_DIR"
    fi
    ( cd "$BH_DIR"
      if command -v uv >/dev/null 2>&1; then uv tool install -e .
      elif command -v pipx >/dev/null 2>&1; then pipx install -e .
      elif command -v pip3 >/dev/null 2>&1; then pip3 install -e .
      else echo "    !! weder uv, pipx noch pip3 gefunden — browser-harness nicht installiert."; fi )
    command -v browser-harness >/dev/null 2>&1 && echo "    installiert nach $BH_DIR"
  fi
fi

cat <<'NEXT'

============================================================
FERTIG. Noch die einmaligen Schritte (Details: INSTALL.md):
1) Gmail-Connector in claude.ai aktivieren (Einstellungen -> Connectors -> Gmail).
2) Fuer Portale/Anhaenge: Chrome oeffnen, chrome://inspect/#remote-debugging aufrufen,
   "Allow remote debugging for this browser instance" anhaken, Popup mit Allow bestaetigen.
3) Optional (headless-Anhaenge im Bulk): Gmail App-Passwort erstellen und
   GMAIL_ADDRESS + GMAIL_APP_PASSWORD als Umgebungsvariablen setzen.

Dann in Claude Code / Codex:  /bewerbung
============================================================
NEXT
