# Bewerbungs-Assistent (Claude / Codex Skill) 🇦🇹

Ein KI-Skill, der deine Bewerbungen von A bis Z erledigt — für eine Stelle oder für hundert:

1. **Liest deinen Lebenslauf** und stellt dich ehrlich ins beste Licht (nichts wird erfunden).
2. **Nimmt Stellen entgegen** (Link, PDF, Ordner, E-Mail) **oder sucht sie** in Österreich (AMS, karriere.at, StepStone, willhaben …) samt Gehalt.
3. **Fragt dich gezielt** nach allem, was die Bewerbung stärker macht (nur was fehlt — nie geraten).
4. **Schreibt das Anschreiben** im Design deines Lebenslaufs, menschlich statt nach KI klingend (der **Humanizer**), als PDF.
5. **Reicht ein** — je nach Stelle:
   - **E-Mail-Bewerbung** → fertiger Gmail-Entwurf mit Einleitung, Empfänger, Ansprechperson und **echt angehängtem** Anschreiben + Lebenslauf.
   - **Bewerbung über ein Portal** (Workday, LinkedIn, Firmen-Website …) → der Assistent öffnet das Portal in deinem Chrome, **füllt die Felder aus und lädt Anschreiben + Lebenslauf hoch**; du loggst dich ein und gibst den letzten Klick frei.
6. **Bei vielen Stellen parallel:** Während du ein Portal durchklickst, werden die nächsten Bewerbungen im Hintergrund fertig geschrieben.

**Du behältst die Kontrolle:** Es wird **nichts automatisch versendet oder abgeschickt**. Gmail bleibt Entwurf, Portale werden erst nach deiner Freigabe abgesendet, und Passwörter tippt der Assistent nie — Login machst immer du.

## Installation in 1 Minute — in Claude Code oder Codex

Öffne diesen Ordner in Claude Code oder Codex und **füge den Text aus [INSTALL_PROMPT.md](INSTALL_PROMPT.md) ein**. Der Assistent installiert alles selbst: den Skill, **browser-harness** (Open Source, wird automatisch mitinstalliert) und führt dich durch die einmalige Gmail-/Chrome-Einrichtung.

Lieber selbst per Skript?
- **macOS/Linux:** `bash ./install.sh` (für Codex: `bash ./install.sh codex`)
- **Windows:** `powershell -ExecutionPolicy Bypass -File .\install.ps1` (Codex: `… .\install.ps1 codex`)

Danach in Claude Code / Codex `/bewerbung` tippen — oder „Schreib mir eine Bewerbung für <Link>".

Vollständige Anleitung inkl. Voraussetzungen: **[INSTALL.md](INSTALL.md)**.

## Was ist alles drin
| Datei | Zweck |
|---|---|
| `SKILL.md` | Der Ablauf (die 5 Phasen, Einzel- und Bulk-Betrieb) |
| `humanize.md` | **Humanizer** — macht das Anschreiben menschlich statt KI-haft |
| `pdf-pipeline.md` | Anschreiben → PDF; echte E-Mail-Anhänge (3 Wege) |
| `portal-submit.md` | Portal-Bewerbung per **browser-harness** (Ausfüllen + Upload) |
| `attach_draft.py` | Gmail-Entwurf mit echten Anhängen (headless, für Bulk) |
| `templates/anschreiben.html` | Anschreiben-Vorlage im CV-Design |
| `install.sh` / `install.ps1` | Automatische Installation (Skill + browser-harness) |
| `INSTALL_PROMPT.md` | Zum Einfügen in Claude Code / Codex |

**browser-harness** (github.com/browser-use/browser-harness, MIT) wird beim Installieren automatisch aus dem offiziellen Repo geholt — du musst nichts manuell klonen.

## Voraussetzungen (Kurzform)
- **Claude Code** (volle Funktion) oder **Codex** auf deinem Rechner (Windows/macOS/Linux) — nicht die reine Web-Version, weil lokaler Browser-Zugriff gebraucht wird.
- **Gmail-Connector** in Claude aktiviert (für die Entwürfe); auf Codex laufen Anhänge über Browser/IMAP.
- Ein **Chromium-Browser** (Chrome/Edge — für PDF und Portale). Für die Portal-Automatik zusätzlich **browser-harness** (installiert der Installer).
