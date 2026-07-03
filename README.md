# AMS-Lifehack — KI-Bewerbungs-Assistent 🇦🇹

Ein Skill für **Claude Code** und **Codex**, der deine Bewerbungen von A bis Z erledigt — für eine Stelle oder für hundert. Er liest deinen Lebenslauf, stellt dich **ehrlich** ins beste Licht, schreibt maßgeschneiderte Anschreiben im Design deines CV, und reicht ein: als fertigen **Gmail-Entwurf mit echten Anhängen** oder — bei Firmen-Portalen — indem er das Portal in deinem Browser **ausfüllt und die PDFs hochlädt**. Bei vielen Stellen läuft die Vorbereitung parallel im Hintergrund, während du Portale durchklickst.

> **Du behältst die Kontrolle:** Es wird nichts automatisch versendet oder abgeschickt. Gmail bleibt Entwurf, Portale werden erst nach deiner Freigabe abgesendet, Passwörter tippt der Assistent nie. Und es wird nichts erfunden — fehlende Anforderungen werden ehrlich adressiert.

## Installation (1 Minute)

```bash
git clone https://github.com/mchivelli/AMS-Lifehack.git
cd AMS-Lifehack
```

Dann **einer** von zwei Wegen:

**A) Von Claude Code / Codex installieren lassen (am einfachsten):**
Öffne den `AMS-Lifehack`-Ordner in Claude Code oder Codex und füge den Text aus [`bewerbung/INSTALL_PROMPT.md`](bewerbung/INSTALL_PROMPT.md) in den Chat ein. Der Assistent installiert Skill **und** browser-harness und führt dich durch Gmail-/Chrome-Setup.

**B) Installer-Skript selbst ausführen:**
```bash
# macOS / Linux
bash ./bewerbung/install.sh            # für Codex:  bash ./bewerbung/install.sh codex

# Windows (PowerShell)
powershell -ExecutionPolicy Bypass -File .\bewerbung\install.ps1     # Codex:  … .\install.ps1 codex
```

Danach in Claude Code / Codex `/bewerbung` tippen — oder „Schreib mir eine Bewerbung für <Stellen-Link>".

Vollständige Anleitung: [`bewerbung/INSTALL.md`](bewerbung/INSTALL.md).

## Was ist drin
| Datei | Zweck |
|---|---|
| `bewerbung/SKILL.md` | Der Ablauf (5 Phasen, Einzel- & Bulk-Betrieb) |
| `bewerbung/humanize.md` | **Humanizer** — Anschreiben menschlich statt KI-haft |
| `bewerbung/pdf-pipeline.md` | Anschreiben → PDF; echte E-Mail-Anhänge (3 Wege) |
| `bewerbung/portal-submit.md` | Portal-Bewerbung per **browser-harness** (Ausfüllen + Upload) |
| `bewerbung/attach_draft.py` | Gmail-Entwurf mit echten Anhängen (headless, für Bulk) |
| `bewerbung/templates/anschreiben.html` | Anschreiben-Vorlage im CV-Design |
| `bewerbung/install.sh` · `install.ps1` | Automatische Installation (Skill + browser-harness) |

## Voraussetzungen
- **Claude Code** (volle Funktion) oder **Codex** lokal (Windows/macOS/Linux) — nicht die reine Web-Version.
- **Gmail-Connector** in Claude aktiviert (für Entwürfe); auf Codex laufen Anhänge über Browser/IMAP.
- Ein **Chromium-Browser** (Chrome/Edge). Für die Portal-Automatik zusätzlich [**browser-harness**](https://github.com/browser-use/browser-harness) — installiert der Installer automatisch.

## Anpassen an andere Länder
Der Skill ist auf Österreich zugeschnitten (Suchquellen, KV-Gehälter, de-AT-Anrede). Für andere Länder in `bewerbung/SKILL.md` (Phase 2) die Suchquellen und Anrede-/Gehaltskonventionen austauschen — der restliche Ablauf bleibt gleich.

## Lizenz
[MIT](LICENSE). Nutzt [browser-harness](https://github.com/browser-use/browser-harness) (ebenfalls MIT), das bei der Installation separat aus dem offiziellen Repo geholt wird.
