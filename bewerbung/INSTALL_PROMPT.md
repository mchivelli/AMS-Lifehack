# Ein-Klick-Installation — in Claude Code oder Codex einfügen

Öffne diesen `bewerbung/`-Ordner in **Claude Code** oder **Codex**, kopiere den Textblock unten in den Chat und schick ihn ab. Der Assistent installiert alles selbst — Skill **und** browser-harness — und führt dich durch die einmalige Einrichtung.

```text
Installiere den Bewerbungs-Assistenten aus diesem Ordner.

1) Führe das Installationsskript aus diesem Verzeichnis aus:
   - macOS/Linux:  bash ./install.sh            (für Codex:  bash ./install.sh codex)
   - Windows:      powershell -ExecutionPolicy Bypass -File .\install.ps1   (Codex:  … .\install.ps1 codex)
   Es kopiert den Skill nach ~/.claude/skills/bewerbung (bzw. ~/.codex/skills/bewerbung)
   und installiert browser-harness von https://github.com/browser-use/browser-harness.
2) Prüfe danach:  browser-harness --doctor
3) Führe mich durch die einmalige Einrichtung aus INSTALL.md und sag mir genau, wo ich klicken muss:
   - Gmail-Connector in claude.ai aktivieren (Einstellungen → Connectors → Gmail).
   - Chrome-Remote-Debugging freischalten: chrome://inspect/#remote-debugging → Checkbox anhaken → im Popup „Allow".
   - Optional: Gmail App-Passwort für headless-Anhänge (GMAIL_ADDRESS + GMAIL_APP_PASSWORD).
4) Bestätige zum Schluss, dass /bewerbung verfügbar ist, und starte es, wenn ich bereit bin.

Wenn ein Schritt Eingaben von mir braucht (z. B. eine Datei, ein Login, eine Entscheidung), frag mich gebündelt danach.
```

Danach einfach `/bewerbung` tippen — oder „Schreib mir eine Bewerbung für <Stellen-Link>, mein Lebenslauf liegt in Downloads".

## Falls du browser-harness lieber offiziell separat aufsetzt
browser-harness bringt einen eigenen Setup-Prompt mit. Alternativ diesen zuerst einfügen:
```text
Set up https://github.com/browser-use/browser-harness for me.
Read `install.md` and follow the steps to install browser-harness and connect it to my browser.
```
