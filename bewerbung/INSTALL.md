# Installation & Einrichtung

Einmalig einrichten, danach läuft alles über `/bewerbung`. Plane ~15 Minuten. Die Portal-Automatik (Schritt 4) brauchst du nur, wenn du dich auch über Firmen-Portale bewerben willst — für reine E-Mail-Bewerbungen reichen Schritte 1–3.

> **Wichtig:** Dieser Skill braucht einen **lokalen Rechner mit Claude Code oder Codex** (Windows, macOS oder Linux) und einem echten Browser. In der reinen Web-Version von Claude (ohne Terminal/Browserzugriff) funktioniert die Portal-Automatik nicht.

---

## Schnellinstallation (empfohlen) — automatisch

**Variante A — von Claude/Codex installieren lassen:** Diesen Ordner in Claude Code oder Codex öffnen und den Text aus **`INSTALL_PROMPT.md`** einfügen. Der Assistent kopiert den Skill, installiert **browser-harness** und führt dich durch Gmail + Chrome.

**Variante B — Installer-Skript selbst ausführen** (aus diesem Ordner):
- **macOS/Linux:** `bash ./install.sh`  · für Codex: `bash ./install.sh codex`
- **Windows (PowerShell):** `powershell -ExecutionPolicy Bypass -File .\install.ps1`  · für Codex: `… .\install.ps1 codex`

Das Skript legt den Skill unter `~/.claude/skills/bewerbung` (bzw. `~/.codex/skills/bewerbung`) ab und installiert **browser-harness** (git clone + uv/pipx/pip). Danach nur noch die einmaligen Schritte 2–4 unten (Gmail, Chrome, optional App-Passwort).

Wer lieber alles von Hand macht, folgt den Schritten 1–4.

---

## Schritt 1 — Den Skill installieren (manuell)

Claude Code und Codex laden Skills aus einem `skills`-Ordner. Kopiere den mitgelieferten Ordner `bewerbung/` (der, in dem diese Datei liegt) an die passende Stelle:

- **Claude Code:** `~/.claude/skills/bewerbung/` (Windows: `C:\Users\<DU>\.claude\skills\bewerbung\`)
- **Codex:** `~/.codex/skills/bewerbung/` (bzw. `$CODEX_HOME/skills/bewerbung/`)
- **Nur für ein Projekt (Claude Code):** `<dein-projekt>/.claude/skills/bewerbung/`

Danach prüfen: `/bewerbung` sollte als Skill auftauchen. Falls nicht, Session neu starten.

> Der Ordner muss `SKILL.md` direkt enthalten, plus `humanize.md`, `pdf-pipeline.md`, `portal-submit.md`, `attach_draft.py` und `templates/anschreiben.html`.

> **Claude Code vs. Codex:** Voll ausgestattet ist der Skill in **Claude Code** (Gmail-Connector, gebündelte Rückfragen, parallele Vorbereitung im Bulk). In **Codex** funktioniert der Kern genauso (CV lesen, Anschreiben, PDF, Portal-Upload und E-Mail-Anhänge über den Browser bzw. `attach_draft.py`); die Gmail-Entwürfe laufen dort über Browser/IMAP statt über den Claude-Connector.

---

## Schritt 2 — Gmail verbinden (für die Entwürfe)

Der Skill legt Bewerbungs-E-Mails als **Entwürfe** in deinem Gmail an (gesendet wird nie automatisch).

1. In **claude.ai** einloggen → **Einstellungen → Connectors** (bzw. „Connectors/Integrationen").
2. **Gmail** verbinden und den Google-Login mit dem gewünschten Konto abschließen.
3. In Claude Code prüfen: `/mcp` zeigt die verbundenen Dienste. Notfalls Session neu starten.

Der Skill testet die Verbindung beim Start selbst und weist dich hin, falls sie fehlt.

> Der MCP-Connector legt Entwürfe **als Text** an. Damit **Anschreiben + Lebenslauf wirklich als Datei am Entwurf hängen**, richte zusätzlich Schritt 2b ein (empfohlen). Ohne 2b stehen die PDF-Pfade im Entwurf und du ziehst die zwei Dateien beim Durchsehen selbst hinein.

### Schritt 2b — Echte E-Mail-Anhänge (Gmail App-Passwort, empfohlen)

Das Skript `attach_draft.py` baut die E-Mail lokal und hängt die PDFs echt an (per IMAP als Entwurf — **gesendet wird nichts**). Dafür braucht Gmail ein App-Passwort:

1. **2-Faktor-Authentifizierung** im Google-Konto aktivieren (falls noch nicht): <https://myaccount.google.com/security>
2. **App-Passwort erstellen:** <https://myaccount.google.com/apppasswords> → Name z. B. „Bewerbungs-Assistent" → Google zeigt ein **16-stelliges Passwort** (Leerzeichen egal).
3. Dem Assistenten dieses Passwort **einmalig** geben, oder dauerhaft als Umgebungsvariablen setzen, damit es immer klappt:
   - **Windows (PowerShell, dauerhaft):**
     ```powershell
     setx GMAIL_ADDRESS "du@gmail.com"
     setx GMAIL_APP_PASSWORD "xxxxxxxxxxxxxxxx"
     ```
     (neues Terminal öffnen, damit die Variablen greifen)
   - **macOS/Linux (in `~/.bashrc` oder `~/.zshrc`):**
     ```bash
     export GMAIL_ADDRESS="du@gmail.com"
     export GMAIL_APP_PASSWORD="xxxxxxxxxxxxxxxx"
     ```

**Sicherheit:** Das App-Passwort ist nur für Mail, jederzeit unter apppasswords widerrufbar, und wird nie in Dateien des Projekts geschrieben — nur als Umgebungsvariable gelesen. IMAP ist bei Gmail standardmäßig aktiv.

---

## Schritt 3 — PDF-Erzeugung (meist schon vorhanden)

Der Skill rendert das Anschreiben mit einem **Chromium-Browser im Hintergrund**. Wenn du **Google Chrome** oder **Microsoft Edge** installiert hast (Edge ist auf Windows vorinstalliert), ist nichts zu tun. Sonst einen der beiden installieren. Der genaue Aufrufbefehl je Betriebssystem steht in `pdf-pipeline.md`.

---

## Schritt 4 — browser-harness (nur für Portal-Bewerbungen)

Damit der Assistent Bewerbungsportale in **deinem** Chrome ausfüllen und die PDFs hochladen kann. Open Source, kostenlos: <https://github.com/browser-use/browser-harness>

### 4a. Installieren
Voraussetzung: **Git** und **Python ≥ 3.11**. Empfohlen mit **uv** (schneller Python-Toolmanager, <https://docs.astral.sh/uv/>):

```bash
git clone https://github.com/browser-use/browser-harness
cd browser-harness
uv tool install -e .
browser-harness --doctor        # zeigt Version + Status
```

Ohne uv geht auch pip/pipx:
```bash
git clone https://github.com/browser-use/browser-harness
cd browser-harness
pipx install -e .          # oder:  pip install -e .
```

`browser-harness` muss danach im Terminal aus **jedem** Ordner aufrufbar sein (auf dem PATH). Test: `browser-harness --doctor`.

### 4b. (Empfohlen) Claude beibringen, wie es browser-harness bedient
Eine Zeile in deine globale Claude-Konfig `~/.claude/CLAUDE.md` (Windows: `C:\Users\<DU>\.claude\CLAUDE.md`) aufnehmen — sie importiert die Bedienanleitung des Tools:

```
@~/Developer/browser-harness/SKILL.md
```
(Pfad an deinen Clone-Ort anpassen.) Optional, aber hilfreich; die für Bewerbungen nötigen Griffe stehen ohnehin in `portal-submit.md`.

### 4c. Chrome für den Zugriff freischalten (einmalig)
browser-harness steuert deinen **laufenden** Chrome, es öffnet keinen eigenen. Damit Chrome das erlaubt:

1. Chrome öffnen (mit dem Profil, in dem du bei den Job-Portalen eingeloggt bist).
2. In die Adresszeile **`chrome://inspect/#remote-debugging`** eingeben.
3. **„Allow remote debugging for this browser instance"** anhaken.
4. Beim ersten Zugriff erscheint ein Popup **„Allow remote debugging?"** → **Allow** klicken. (Die Checkbox ist danach dauerhaft gesetzt; das Popup kann bei Chrome 144+ gelegentlich wiederkommen.)

Test, dass die Verbindung steht:
```bash
browser-harness <<'PY'
print(page_info())
PY
```
Kommt eine Seiten-Info zurück → fertig. Kommt ein „CDP WS handshake failed / timeout" → Schritt 3 oben (Allow) ist noch offen.

---

## Erster Lauf

1. Deinen Lebenslauf als **PDF** bereithalten (idealerweise im Downloads- oder Projektordner — der Skill sucht dort und schlägt Funde vor).
2. In Claude Code: `/bewerbung` — oder direkt z. B.
   - „Schreib mir eine Bewerbung für <Job-Link>, mein Lebenslauf liegt in Downloads."
   - „Such mir Stellen als Bürokauffrau in Graz, Vollzeit, und bewirb mich bei den besten fünf."
3. Der Assistent liest den CV, fragt gebündelt nach, was fehlt, schreibt die Anschreiben und legt Gmail-Entwürfe an bzw. führt dich durch die Portale.
4. **Du prüfst und gibst frei:** Entwürfe in Gmail durchsehen und senden; bei Portalen einloggen und den finalen Absende-Klick freigeben.

---

## Sicherheit & Datenschutz
- **Nichts wird automatisch verschickt.** Gmail bleibt Entwurf; Portale werden erst nach deiner ausdrücklichen Freigabe abgesendet.
- **Passwörter tippt der Assistent nie.** Logins und Captchas machst immer du selbst.
- **Es wird nichts erfunden.** Der Skill formuliert deine echten Qualifikationen stark, behauptet aber keine Titel, Abschlüsse oder Erfahrungen, die du nicht hast — fehlende Anforderungen werden ehrlich adressiert.
- Deine Dateien bleiben lokal; nach außen gehen nur die Inhalte, die du in Entwürfen/Portalen selbst absendest.

---

## Fehlerbehebung Browser-Verbindung
`browser-harness --doctor` zeigt die zwei entscheidenden Zeilen `chrome running` und `daemon alive`:
- **chrome FAIL** → Chrome ist nicht offen. Chrome mit deinem Profil starten und erneut testen.
- **chrome ok, daemon FAIL** → Schritt 4c ist unvollständig: `chrome://inspect/#remote-debugging` öffnen, Checkbox anhaken, Popup mit **Allow** bestätigen.
- **beides ok, aber Aufruf schlägt fehl** → veralteter Daemon. In Chrome kurz eine echte Seite öffnen und erneut testen; hilft das nicht, Chrome komplett schließen und neu öffnen.

Mehr Hintergrund im browser-harness-Repo (`install.md`, Abschnitt „Browser connection setup and troubleshooting").

---

## Anpassen an andere Länder/Portale
Der Skill ist auf Österreich zugeschnitten (Suchquellen, KV-Gehaltsangaben, de-AT-Anrede mit Titeln). Für andere Länder in `SKILL.md`, Phase 2, die Suchquellen austauschen und die Anrede-/Gehaltskonventionen anpassen — der restliche Ablauf bleibt gleich.
