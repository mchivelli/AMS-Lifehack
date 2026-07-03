# PDF- und Draft-Pipeline

## 1. HTML → PDF (Chromium-basierter Browser, headless)

Jeder Chromium-Browser (Google Chrome, Microsoft Edge, Chromium, Brave) kann headless drucken — ohne Zusatzinstallation. Den vorhandenen Browser nehmen, Befehl je nach Betriebssystem:

**Windows** (Edge ist meist vorinstalliert; Git-Bash-Form):
```bash
EDGE="C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
[ -f "$EDGE" ] || EDGE="C:/Program Files/Microsoft/Edge/Application/msedge.exe"
[ -f "$EDGE" ] || EDGE="C:/Program Files/Google/Chrome/Application/chrome.exe"
"$EDGE" --headless --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="$(cygpath -w "/pfad/zu/anschreiben.pdf")" \
  "file:///C:/pfad/zu/anschreiben.html"
```
**macOS:**
```bash
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="/pfad/zu/anschreiben.pdf" "file:///pfad/zu/anschreiben.html"
```
**Linux:**
```bash
google-chrome --headless --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="/pfad/zu/anschreiben.pdf" "file:///pfad/zu/anschreiben.html"
# oder chromium / chromium-browser / microsoft-edge
```

Gotchas:
- Auf Windows braucht `--print-to-pdf=` einen **Windows-Pfad** (Backslashes → `cygpath -w`), die Quelle eine **file:///-URL mit Forward-Slashes**. Auf mac/Linux sind beides normale POSIX-Pfade.
- `--no-pdf-header-footer` ist Pflicht, sonst druckt der Browser Datum/URL auf den Brief.
- Stderr-Zeilen (GPU, „Language Detection Model" o. Ä.) sind harmlos; Erfolgskriterium ist „N bytes written to file" bzw. die existierende PDF-Datei.
- Manche neueren Builds brauchen `--headless=new` statt `--headless`. Bei leerem PDF darauf umstellen.
- Danach das PDF mit Read **visuell** prüfen: genau 1 Seite, Umlaute korrekt, kein abgeschnittener Footer.

## 2. Gmail-Draft — Text-Only (echte Anhänge gehen NICHT über das MCP)

**Wichtig:** Das Gmail-MCP `create_draft` nimmt Anhänge nur als base64-String im `content`-Feld — und dieser String ist ein **vom Modell erzeugtes Tool-Argument**. Es gibt keinen Datei-Pfad-Parameter und keinen Weg, Shell-Output in ein Argument zu „pipen".

Rechnung, warum das bei echten Dokumenten scheitert:
- base64 ≈ 1,37 Zeichen/Byte, ~1 Token/Zeichen.
- Anschreiben ~48 KB → ~65 000 Zeichen → **~62 000 Tokens**.
- Lebenslauf ~197 KB → ~263 000 Zeichen → **~250 000 Tokens**. Beide zusammen ~312 000 Tokens in EINEM Tool-Aufruf → weit über jedem Ausgabe-Budget.
- Zusätzlich: `base64 -w0` >30 KB wird in eine Datei ausgelagert (nicht inline gezeigt), Read kappt große Dateien bei ~25 000 Tokens — der String lässt sich also nicht mal fehlerfrei in den Kontext laden. Ein Subagent hilft NICHT (base64 muss immer irgendein Modell ausgeben). Ein Mini-Test mit winziger PDF „funktioniert" und täuscht — er generalisiert nicht.

Also **kein PDF-Anhang über das MCP** und keine Teil-Anhänge (halber, unlöschbarer Draft — das MCP kann Drafts weder löschen noch editieren).

### Echte Anhänge OHNE App-Passwort: Gmail-Weboberfläche per browser-harness (verifiziert 2026-07-02) — EINFACHSTER WEG
Ist der User in seinem Chrome bei Gmail eingeloggt und browser-harness verbunden (chrome://inspect freigeschaltet), die Anhänge direkt über die Gmail-UI setzen — kein Passwort, kein Skript. Bewährter Ablauf:
1. Compose vorbefüllt öffnen: `new_tab("https://mail.google.com/mail/u/0/?view=cm&fs=1&tf=1&to=<adresse>&su=<Betreff>")`. Der **`body`-URL-Parameter wird von Gmail oft verworfen**, und Sonderzeichen im Betreff (z. B. „–") werden zu Mojibake → im URL einen **Bindestrich `-`** nehmen und den Betreff sicherheitshalber per JS setzen: `var s=document.querySelector('input[name=subjectbox]'); s.value="…"; s.dispatchEvent(new Event('input',{bubbles:true}))`.
2. Body einfügen: Feld fokussieren und `document.execCommand("insertText", false, <text>)` — mehrzeilen-/unicode-sicher, meldet den Text an Gmail. **Nicht** `innerHTML` (Gmail-TrustedTypes blockt), **nicht** `cdp("Input.insertText")` (Session-Fehler). Body-Selector: `div[aria-label="Message Body"]`.
3. PDFs anhängen: `upload_file("input[type=file]", r"C:\…\Anschreiben_Nachname.pdf")`, ~3 s warten, dann für den Lebenslauf wiederholen (ein persistenter File-Input nimmt beide nacheinander).
4. Gmail speichert automatisch als Entwurf („Draft saved"). Prüfen: `list_drafts` mit `query: "has:attachment"`. Gesendet wird nichts.

Der einfachste Weg für den User, der browser-harness ohnehin für Portale einrichtet — kein zusätzliches Setup.

### Echte Anhänge headless / im Bulk: `attach_draft.py` (IMAP APPEND) — ohne Browser
`attach_draft.py` (im Skill-Ordner) baut die komplette MIME-Mail **lokal in Python** — base64 passiert dort, nie im Modell-Kontext — und legt sie per IMAP APPEND als Entwurf in Gmail ab. **Gesendet wird nichts.** Einmalige Voraussetzung: Gmail-**App-Passwort** (2-Faktor nötig), bereitgestellt als Umgebungsvariablen `GMAIL_ADDRESS` + `GMAIL_APP_PASSWORD` (Einrichtung in INSTALL.md). Das Secret NIE als Argument oder in dauerhafte Dateien schreiben.

Body vorher in eine UTF-8-Textdatei schreiben, dann:
```bash
GMAIL_ADDRESS="du@gmail.com" GMAIL_APP_PASSWORD="xxxxxxxxxxxxxxxx" \
python "<skill-ordner>/attach_draft.py" \
  --to "bewerbung@firma.at" \
  --subject "Bewerbung als <Position> – <Vorname Nachname> (Ref. <Nr>)" \
  --body-file "/pfad/body.txt" \
  --attach "/pfad/Anschreiben_Nachname.pdf" \
  --attach "/pfad/Lebenslauf_Nachname.pdf"
```
Erfolg = Zeile `OK draft angelegt in [Gmail]/Drafts …`. Verifizieren per MCP: `list_drafts` mit `query: "has:attachment subject:\"<Betreff>\""`. Portal-only-Stellen brauchen keinen Mail-Anhang (Upload läuft über den Browser, portal-submit.md).

### Fallback ohne App-Passwort: Text-Draft per MCP
Ist kein App-Passwort eingerichtet, Text-Draft mit PDF-Pfaden anlegen (User hängt beim Durchgehen selbst an):
```
create_draft({
  to: ["bewerbung@firma.at"],   // Portal-only → eigene Adresse des Users
  subject: "Bewerbung als <Position> – <Vorname Nachname> (Ref. <Nr>)",
  body: "<Portal-Link falls Portal>\n\nPDFs zum Anhängen/Hochladen:\n- <abs. Pfad Anschreiben.pdf>\n- <abs. Pfad Lebenslauf.pdf>\n\n<kurze Einleitung mit Anrede + Hook>\n\nMit freundlichen Grüßen\n<Name>\n<Signatur>"
})
```

## 3. Grenzen des Gmail-MCP
- Anhänge nur für Mini-Dateien praktikabel → bei realen Bewerbungen Text-Draft + manuell anhängen, oder Portal-Upload per Browser.
- Drafts können **nicht gelöscht oder editiert** werden. Ersetzen = neuer Draft; alten beim Durchgehen verwerfen.
- `to`/`cc`/`bcc` akzeptieren nur nackte Adressen (`name@firma.at`), kein `"Name <adresse>"`.
- Es wird nie automatisch gesendet — `create_draft` erzeugt ausschließlich Entwürfe.
- Gmail wandelt URLs im `body` beim Speichern in `google.com/url?q=…`-Weiterleitungen um (Anzeige-Kosmetik) — der Link funktioniert trotzdem.
