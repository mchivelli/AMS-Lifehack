# Portal-Einreichung per browser-harness

Für Stellen, die auf ihrer **eigenen Plattform** beworben werden wollen (Workday, SmartRecruiters, Greenhouse, Lever, LinkedIn Easy Apply, Firmen-ATS, einfache Web-Formulare). browser-harness steuert den echten Chrome des Users per CDP — es füllt aus und lädt hoch, der User loggt sich ein und klickt am Ende „Absenden".

**browser-harness muss installiert sein** (`browser-harness` auf dem PATH). Ist es das nicht → INSTALL.md dieses Pakets, Abschnitt „browser-harness", befolgen (öffentliches Repo: github.com/browser-use/browser-harness). Aufruf immer per Heredoc:
```bash
browser-harness <<'PY'
new_tab("https://…")      # ERSTE Navigation IMMER new_tab, nie goto_url (goto klobbert den aktiven Tab des Users)
wait_for_load()
print(page_info())
PY
```
Kern-Helfer (vorimportiert): `new_tab`, `goto_url`, `wait_for_load`, `page_info`, `capture_screenshot`, `click_at_xy(x,y)`, `js(...)`, `upload_file(selector, path)`, `ensure_real_tab`, `list_tabs`, `switch_tab`, `http_get`.

## Eiserne Regeln
- **Nie Zugangsdaten tippen.** Login-/Captcha-/2FA-Wand → anhalten, dem User genau sagen, was er einloggen/lösen soll, warten. Erst danach weiter.
- **Nie automatisch absenden.** Formular füllen + Anhänge hoch + Screenshot zur Kontrolle → dann wartet der Skill auf ein ausdrückliches „OK, absenden" des Users, bevor der Submit-Button geklickt wird. Der User kann auch selbst klicken.
- **Nach jeder Aktion re-screenshotten** und prüfen, ob der Schritt wirklich saß (Feld gefüllt? Datei angenommen? nächste Seite?).
- Koordinaten-Klick ist Default (`capture_screenshot()` → Pixel ablesen → `click_at_xy`). Nur bei unsichtbaren Zielen (hidden file input) auf DOM/`js` ausweichen.

## Erstmalige Einrichtung (dem User einmal erklären — genau diese Klicks)
Beim allerersten Aufruf verlangt browser-harness, dass Chrome Remote-Debugging erlaubt. Das Tool druckt die Anleitung selbst; sie lautet konkret:
1. **Chrome offen lassen** (browser-harness verbindet sich mit dem laufenden Chrome, startet keinen eigenen).
2. In Chrome die Adresse **`chrome://inspect/#remote-debugging`** öffnen.
3. Dort **„Allow remote debugging for this browser instance" anhaken** und im erscheinenden Popup **„Allow" klicken**.
4. Danach den browser-harness-Aufruf **erneut ausführen** — der Verbindungs-Check unten muss jetzt eine echte Tab-URL liefern.
Klemmt es weiterhin: `browser-harness --doctor` zeigt `chrome running` und `daemon alive`; Details in der INSTALL.md („Fehlerbehebung Browser-Verbindung"). Wird der CDP-Handshake-Timeout-Fehler gezeigt, ist Schritt 3 noch offen — den User genau dorthin führen und warten.
5. **In den Portalen eingeloggt sein** (oder sich einloggen, sobald der Skill die Login-Seite öffnet). Viele ATS verlangen ein kostenloses Bewerber-Konto; das legt der User einmal an, der Skill füllt danach aus.
6. **Ablauf, den der User erwartet:** „Ich öffne die Bewerbungsseite in deinem Chrome. Kommt eine Anmeldung, loggst du dich ein (ich tippe nie Passwörter). Dann fülle ich die Felder aus deinen Daten, lade Anschreiben + Lebenslauf hoch und mache einen Screenshot. Du prüfst und sagst ‚absenden' — oder klickst selbst."

## Verbindungs-Check (vor der ersten Portal-Stelle)
```bash
browser-harness <<'PY'
print("alive:", daemon_alive())
for t in list_tabs():
    print(t.get("url","")[:70])
tab = ensure_real_tab()
print("attached:", page_info().get("url","")[:70])
PY
```
Kommt eine echte Tab-URL zurück → verbunden. Fehlt Chrome/Verbindung → dem User sagen: Chrome öffnen, ggf. install.md, dann erneut.

## Generischer Portal-Ablauf (ein Job)
Eingaben aus dem **Packet** der Stelle (siehe SKILL.md Phase 4): Vorname, Nachname, E-Mail, Telefon, Adresse/PLZ/Ort, Land, Anschreiben-Text, frühester Eintritt, Gehaltsvorstellung, Arbeitserlaubnis, LinkedIn/Portfolio, absolute Pfade Anschreiben-PDF + Lebenslauf-PDF, plus Antworten auf Standard-Screening-Fragen.

1. `new_tab(bewerbungs_url)`, `wait_for_load()`, `capture_screenshot()`.
2. Seitentyp erkennen (Screenshot + `page_info()`), passenden Ablauf unten wählen.
3. Login-Wand? → **anhalten, User einloggen lassen**, dann weiter.
4. Felder füllen: sichtbare Textfelder per `click_at_xy` fokussieren und tippen; Dropdowns/Selects siehe `interaction-skills/dropdowns.md`.
5. **Datei-Upload:** `upload_file("input[type=file]", r"C:\...\Lebenslauf_Nachname.pdf")` — den passenden Datei-Input-Selector nehmen (oft mehrere: CV, Anschreiben getrennt). Bei Upload-Buttons, die einen nativen Dialog öffnen: den versteckten `input[type=file]` direkt mit `upload_file` bedienen statt den Button zu klicken. Danach ~2–3 s warten und per Screenshot prüfen, ob der Dateiname erscheint.
6. Restfelder/Checkboxen (Datenschutz-Zustimmung etc.) setzen.
7. `capture_screenshot()` der fertigen Seite → dem User zur Kontrolle zeigen, offene Pflichtfelder benennen.
8. Auf „absenden"-Freigabe warten → Submit klicken → Bestätigungs-Screenshot → im Queue-Eintrag als „eingereicht" markieren.

## Portal-Typen (Kurzhinweise)
- **Workday** (z. B. A1): „Apply" → meist Konto/Login zuerst (anhalten). Autofill-from-Resume-Schritt oft möglich → Lebenslauf-PDF hochladen, dann Felder korrigieren. Mehrseitig (Experience/Education/Questions/Review) — Seite für Seite, nach jeder „Next" screenshotten.
- **SmartRecruiters / Greenhouse / Lever:** meist einseitig, ohne Pflicht-Konto: Name/E-Mail/Telefon, Resume-Upload (triggert Autofill), optional Cover-Letter-Feld (dort den Anschreiben-Text einfügen) + PDF, ein paar Screening-Fragen, Submit.
- **LinkedIn Easy Apply:** User muss bei LinkedIn eingeloggt sein; mehrstufiger Modal-Dialog (Kontakt → Resume → Fragen → Review). CV als „media" hochladen, Fragen aus dem Packet, dann Review — Submit erst nach User-OK.
- **Einfaches Formular / „Bewerbung per E-Mail" getarnt:** ist es in Wahrheit ein `mailto:` oder Kontaktformular → wenn E-Mail-Adresse sichtbar, lieber den Gmail-Weg (Text-Draft) nehmen statt Browser.

## Parallelität — der Kern von „100 Bewerbungen effortless"
Während der User **eine** Portal-Stelle durchklickt, laufen im Hintergrund die Vorbereitungs-Subagenten (Spur A in SKILL.md) für die übrigen Stellen weiter: Anschreiben schreiben, humanisieren, PDF rendern, Packet bauen, E-Mail-Drafts anlegen. Der Browser ist nur für Spur B nötig; Spur A braucht ihn nie. So ist nie Leerlauf: Klick-Zeit des Menschen = Rechenzeit der Vorbereitung.

Der Orchestrator (SKILL.md) startet Spur A als Hintergrund-Agenten und beginnt sofort Spur B mit der ersten fertigen Stelle. Fertige Packets reihen sich hinten an.

### Echt-paralleles Einreichen (optional, fortgeschritten)
Nur wenn der User es will und `BROWSER_USE_API_KEY` gesetzt ist: mehrere **Remote-Browser** (je Subagent ein eigener `BU_NAME`, isoliert) reichen mehrere Portale gleichzeitig ein. Logins via Profile-Sync (`interaction-skills/profile-sync.md`). Fragil bei Captcha/Konto-Zwang — für die meisten User bleibt der lokale, geführte Ein-Browser-Weg der zuverlässige Default. Nicht ungefragt starten (Remote-Browser kosten bis Timeout).

## Gelerntes sichern
Stößt du bei einem Portal auf etwas Stabiles (Selector eines Datei-Inputs, URL-Muster, versteckter Wait, Reihenfolge der Modal-Schritte), notiere es knapp als wiederverwendbares Rezept — bei aktivierten Domain-Skills (`BH_DOMAIN_SKILLS=1`) als PR unter `agent-workspace/domain-skills/<host>/`, sonst als kurzer Block in diesem File unter „Portal-Typen". Keine Pixel-Koordinaten (brechen bei Layoutänderung), keine Secrets.
