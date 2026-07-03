---
name: bewerbung
description: End-to-end Bewerbungs-Workflow für Österreich, von einer bis ~100 Stellen. Gmail prüfen, Lebenslauf ehrlich steelmannen, Stellen entgegennehmen (Link/PDF/Ordner/Mail) oder in AT suchen (mit Gehalt), gezielte Rückfragen via AskUserQuestion, Anschreiben im CV-Design als PDF, dann je nach Kanal: fertiger Gmail-Draft ODER geführte Portal-Einreichung per browser-harness. Bulk läuft zweispurig — Vorbereitung parallel im Hintergrund, während der User Portale durchklickt. Triggers on "/bewerbung", "Bewerbung schreiben", "Anschreiben", "Jobsuche", "Stellenausschreibung", "Lebenslauf/CV bewerben", "AMS", "viele Bewerbungen".
---

# bewerbung

Schnell, gründlich, ehrlich — von einer Bewerbung bis zu ~100. Läuft auf Sonnet. **Arbeitet im Kontext**, Artefakte im Projektordner sind nur: pro Stelle das Anschreiben-PDF (+ bei Bulk ein winziges `packet.json`) und der Gmail-Draft; bei Bulk zusätzlich EINE Warteschlangen-Datei für Fortschritt/Wiederaufnahme. Kein Meta-Scaffolding (kein profil/notizen/design-tokens.md).

## Grundregeln
1. **Ehrlich steelmannen.** Stärkste _wahre_ Darstellung; NIEMALS Fähigkeiten, Titel, Abschlüsse, Zeiträume, Erfahrungen erfinden. Fehlende Muss-Anforderungen offensiv-ehrlich adressieren.
2. **Es wird nichts versendet oder abgesendet ohne den User.** Gmail: nur Drafts. Portal (browser-harness): Formular wird gefüllt und Anhänge hochgeladen, aber **Submit klickt nur der User bzw. erst nach ausdrücklicher Freigabe**. browser-harness **tippt nie Zugangsdaten** — Login/Captcha macht der User.
3. **AskUserQuestion nur im Hauptthread**, gebündelt VOR jedem Parallel-Fanout (Subagenten fragen nicht).
4. **Proaktiv, aber gated.** So viel wie möglich automatisch vorbereiten; anhalten nur an echten menschlichen Toren (Login, Captcha, finaler Submit, echte Scope-Frage).

## Interaktion mit dem User — nachfragen & Dateien hochladen
- **Fehlt etwas Wichtiges, wird gefragt — nicht geraten.** Immer per AskUserQuestion und **gebündelt** (nie mitten im Parallel-Lauf): fehlender Lebenslauf, unklarer Bewerbungskanal, fehlende Muss-Qualifikation, Gehaltsvorstellung, Verfügbarkeit, Standard-Formularantworten. Was nicht sicher aus CV/Inserat/Impressum hervorgeht, wird erfragt, bevor etwas geschrieben oder eingereicht wird.
- **Der Assistent lädt die Dateien selbst hoch/hängt sie an**, der User tippt keine Formulare ab: Portal → `upload_file(...)` lädt Anschreiben- und Lebenslauf-PDF direkt ins Formular (portal-submit.md); Gmail → `attach_draft.py` hängt die PDFs echt an den Entwurf (Fallback ohne App-Passwort: Pfade im Draft-Text zum Reinziehen), siehe pdf-pipeline.md.
- **Der User bleibt in Kontrolle:** Login/Captcha macht der User, der finale Submit passiert nur nach ausdrücklicher Freigabe, Gmail bleibt Entwurf. Zugangsdaten tippt der Assistent nie.

## Betriebsarten
- **Einzeln** (1 Stelle): Phasen linear, alles im Kontext.
- **Bulk** (mehrere/viele Stellen): der Zwei-Spuren-Motor in Phase 4. Ab hier eine Warteschlangen-Datei `bewerbungen/_warteschlange.md`.

## Phase 0 — Gmail sicherstellen
ToolSearch `select:mcp__claude_ai_Gmail__list_labels,mcp__claude_ai_Gmail__create_draft,mcp__claude_ai_Gmail__search_threads,mcp__claude_ai_Gmail__get_thread,mcp__claude_ai_Gmail__list_drafts`. Ping `list_labels` (`pageSize:1`). Fehlt/Auth-Fehler → User anleiten (claude.ai → Einstellungen → Connectors → Gmail; dann `/mcp` bzw. Session neu) und warten, bis der Ping klappt.

## Phase 1 — Lebenslauf lesen und steelmannen (im Kontext)
Per Glob in Downloads + Projektordner nach `*lebenslauf*`/`*cv*`/`*bewerbung*`-PDFs suchen, Funde anbieten; sonst um Pfad bitten (PDF; DOCX → PDF-Export erbitten). PDF mit Read **visuell** lesen, im Kontext festhalten: Stationen+Zeiträume, Ausbildung, Skills, Sprachen, Lücken; Steelman pro Station (stärkste wahre Lesart + übertragbare Kompetenzen) + ehrliche Schwachstellen; Design-Cues (Akzentfarbe-Hex, Serif/Sans, Namens-/Kopfstil, Trenner). Steelman in 3–4 Sätzen zurückspielen. CV nach `bewerbungen/cv.pdf` kopieren (Anhang-/Upload-Master), Größe notieren.

## Phase 2 — Stellen beschaffen + Kanal je Stelle bestimmen
Klären (AskUserQuestion): **vorhanden** (Link/PDF/Ordner/Mail) oder **suchen**.

**Vorhanden:** je Quelle einlesen (WebFetch/Read/`get_thread`). Pro Stelle im Kontext festhalten: Position, Firma, Ort, Gehalt, Muss-/Kann-Anforderungen, Referenz, Quelle, **Kanal** und **Kontaktperson+Anschrift**:
- **Kanal = email**, wenn eine Bewerbungs-E-Mail im Inserat steht.
- **Kanal = portal**, wenn nur „Jetzt bewerben"/Portal (Workday, SmartRecruiters, Greenhouse, Lever, LinkedIn, Firmen-ATS).
- **Kontaktperson/Anschrift:** fehlt sie im Inserat → Jobseite genauer prüfen **und das Impressum des Arbeitgebers** aufrufen (exakter Firmenwortlaut, Straße, PLZ/Ort) sowie nach Recruiter-Namen suchen. Nichts Erfundenes; nicht Gefundenes = „keine Kontaktperson genannt".

**Suchen:** Kriterien per AskUserQuestion (Ort/Remote, Rolle/Branche, Gehaltsuntergrenze, Pensum). Mehrere Such-Agenten **parallel** (Agent, ein Batch, `general-purpose`) je Quelle — AMS eJob-Room, karriere.at, StepStone.at, willhaben.at/jobs, Indeed.at/LinkedIn — Rückgabe: Titel, Firma, Ort, **Gehalt** (AT-Pflichtangabe), Link, 2-Satz-Kurzfassung, Kanal/Kontakt falls sichtbar. Dedupen, nach Match sortieren, als Liste mit Gehalt zeigen, Auswahl per AskUserQuestion (`multiSelect`). Bei „alle" / großer Zahl → Bulk.

## Phase 3 — Gap-Fragen + Standard-Antworten (gebündelt, EINMAL)
Anforderungen gegen den CV matchen. Die Fragen destillieren, die die Stellen **erreichbarer machen** (echte Projekte auch privat? Führerschein? messbares Ergebnis zu Station Y?) — keine, deren Antwort im CV steht. Über alle Stellen dedupen, in 1–2 AskUserQuestion-Runden (max. 4/Runde). Fehlende Muss-Qualifikation → ehrliche Gegenstrategie.

**Für Bulk zusätzlich die Standard-Formularantworten einmalig abfragen** (füllen später jedes Portal-Packet, sparen 100× Nachfragen):
frühester Eintritt/Verfügbarkeit · Gehaltsvorstellung (oder „laut KV/verhandelbar") · Arbeitserlaubnis/Staatsbürgerschaft (EU/AT?) · Wohnort/Umzugsbereitschaft · Kündigungsfrist · LinkedIn/Portfolio-URL · gewünschte **Signatur** unter dem Namen. Antworten im Kontext halten (bei Bulk oben in `_warteschlange.md` als „Stammdaten"-Block).

## Phase 4 — Produktion

### Einzeln (1 Stelle)
a–d hier im Hauptthread:
a. **Anschreiben** (de-AT, max. 1 Seite): Betreff „Bewerbung als <Position>" (+Ref.); Anrede exakt an die Kontaktperson inkl. Titel, sonst „Sehr geehrte Damen und Herren"; Einstieg ohne Floskel; Hauptteil verzahnt 2–3 Inserats-Anforderungen mit echten Belegen; fehlende Muss ehrlich; Schluss mit Verfügbarkeit + Gesprächswunsch, kein Konjunktiv-Teppich.
b. **Humanize** per [humanize.md](humanize.md).
c. **Rendern** per [templates/anschreiben.html](templates/anschreiben.html) mit CSS-Variablen aus den Design-Cues → PDF per [pdf-pipeline.md](pdf-pipeline.md); PDF einmal mit Read prüfen (1 Seite? Umlaute? Umbrüche?).
d. **Ausliefern nach Kanal:**
   - **email** → Gmail-Draft mit echten Anhängen via `attach_draft.py` (Fallback Text-Draft), siehe „Draft-Regel".
   - **portal** → geführte Einreichung per [portal-submit.md](portal-submit.md) (Browser lädt die PDFs direkt hoch). Zusätzlich als Sicherungsnetz einen Gmail-Draft mit Portal-Link (+ Anhängen falls App-Passwort da) anlegen.

### Bulk (Zwei-Spuren-Motor — das Herz von „100 effortless")
Zwei Spuren laufen **gleichzeitig**; der Browser wird nur in Spur B gebraucht, Spur A nie.

**Spur A — Vorbereitung (automatisch, parallel, Hintergrund).** `_warteschlange.md` mit Stammdaten-Block + einer Zeile pro Stelle anlegen (Titel · Firma · Kanal · Status). Dann Vorbereitungs-Subagenten in **Wellen von ~6 gleichzeitig** starten (Agent, `run_in_background`; nach jeder fertigen nachrücken, bis alle durch). Jeder Agent macht für seine Stelle a–c **plus** baut das Packet und legt es ab:
   - `bewerbungen/stellen/<slug>/anschreiben.pdf`
   - `bewerbungen/stellen/<slug>/packet.json` — Felddaten fürs Portal/den Draft:
     `{ position, firma, ref, kanal, bewerbungs_url|email, kontaktperson, anrede, vorname, nachname, email, telefon, adresse, plz, ort, land, anschreiben_text (Kurzeinleitung), frühester_eintritt, gehaltsvorstellung, arbeitserlaubnis, linkedin, cv_pdf, anschreiben_pdf, screening_antworten:[{frage,antwort}] }`
   - Für **email**-Stellen legt der Agent gleich den Gmail-Draft an (mit echten Anhängen via `attach_draft.py`, wenn `GMAIL_APP_PASSWORD` im Env steht; sonst Text-Draft) und notiert das im Packet.
   Rückgabe knapp: slug, Kanal, Draft-ID (falls email), 1-Satz-Hook, offene Probleme. Orchestrator markiert die Zeile in `_warteschlange.md` als „bereit".

**Spur B — Einreichung (geführt, seriell, User am Browser).** Sobald die **erste** Stelle „bereit" ist, sofort starten — Spur A läuft im Hintergrund weiter:
   - **email**-Stellen: Draft liegt schon → in der Übersicht als „Draft bereit" listen, nichts zu klicken.
   - **portal**-Stellen: [portal-submit.md](portal-submit.md) — Verbindungs-Check, dann pro Stelle: Seite öffnen, User loggt sich ein (Skill tippt nie Zugangsdaten), Felder + Uploads aus dem Packet, Screenshot zur Kontrolle, auf „absenden"-Freigabe warten. Danach Zeile = „eingereicht".
   Eine Portal-Stelle nach der anderen; die Klick-Zeit des Users überlappt mit Spur A.

**Draft-Regel (Gmail, für email + Portal-Sicherungsnetz)** — echte Anhänge auf einem von drei Wegen (Details + verifizierte Rezepte in [pdf-pipeline.md](pdf-pipeline.md)); `create_draft` selbst kann keine realen PDFs anhängen (base64 = modell-erzeugtes Argument, sprengt das Budget):
- **Browser (kein Passwort, einfachster Weg):** wenn browser-harness verbunden + Gmail eingeloggt ist — Compose per URL vorbefüllen, Body via `execCommand("insertText")`, PDFs via `upload_file`; Gmail speichert automatisch als Entwurf. Verifiziert.
- **Headless / Bulk:** `attach_draft.py` (IMAP APPEND), wenn `GMAIL_APP_PASSWORD` gesetzt ist — ohne Browser, ideal für viele Stellen.
- **Fallback ohne beides:** MCP-Text-Draft mit den zwei PDF-Pfaden zum Selbst-Anhängen.
- Alle: `to` = Bewerbungsadresse (Portal-only → eigene Adresse des Users) · `subject` „Bewerbung als <Position> – <Name> (Ref.)" · Body = (Portal-Link falls Portal) + kurze Einleitung (Anrede + Hook, nicht der erste Satz des Anschreibens) + Gruß + Name + Signatur. Gesendet wird nichts.

### Laufende Änderungen
Ändert der User CV/Signatur/Stammdaten mittendrin → sofort in `cv.pdf` bzw. `_warteschlange.md` schreiben; noch nicht gestartete Spur-A-Agenten lesen den neuen Stand. Fertige Drafts/PDFs bei Bedarf gezielt neu erzeugen (alten Draft als veraltet markieren; MCP kann Drafts nicht löschen).

## Phase 5 — Abschluss (in der Antwort; bei Bulk gespiegelt in `_warteschlange.md`)
Kompakt: je Stelle Kanal, Draft-ID bzw. „eingereicht/offen", gewählter Hook in einem Satz, PDF-Pfad, was offen blieb (Login nötig, fehlende Kontaktperson, Pflichtfeld). Erinnern: Gmail-Drafts durchgehen + PDFs anhängen/hochladen; Portal-Submits, die noch auf Freigabe warten, freigeben. Nichts geht ohne den User raus.
