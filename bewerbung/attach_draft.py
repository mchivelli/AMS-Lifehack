#!/usr/bin/env python3
"""Gmail-Entwurf MIT echten Datei-Anhängen anlegen — via IMAP APPEND.

Warum: Das Gmail-MCP `create_draft` kann keine realen PDFs anhängen (base64 müsste
als Tool-Argument vom Modell ausgegeben werden, sprengt das Budget). IMAP APPEND baut
die komplette MIME-Mail lokal in Python (base64 passiert hier, nie im Modell-Kontext)
und legt sie als Entwurf ab — GESENDET WIRD NICHTS.

Zugangsdaten aus Umgebungsvariablen (Secret nie als Argument, nie im Transcript):
  GMAIL_ADDRESS        z. B. du@gmail.com
  GMAIL_APP_PASSWORD   16-stelliges App-Passwort (2-Faktor nötig; myaccount.google.com/apppasswords)

Aufruf:
  python attach_draft.py \
     --to "bewerbung@firma.at" \
     --subject "Bewerbung als ... (Ref. ...)" \
     --body-file /pfad/body.txt \
     --attach /pfad/Anschreiben_Nachname.pdf \
     --attach /pfad/Lebenslauf_Nachname.pdf

Mehrere --to und --attach erlaubt. --from-name optional (Anzeigename).
Exit 0 + Zeile "OK draft angelegt in <folder>" bei Erfolg.
"""
import argparse
import imaplib
import mimetypes
import os
import re
import sys
import time
from email.message import EmailMessage
from email.utils import formatdate


def find_drafts_folder(imap):
    """Ermittelt den Entwürfe-Ordner über das \\Drafts-Special-Use-Flag."""
    typ, data = imap.list()
    if typ == "OK":
        for raw in data:
            line = raw.decode(errors="replace") if isinstance(raw, (bytes, bytearray)) else str(raw)
            if "\\Drafts" in line:
                names = re.findall(r'"([^"]*)"', line)
                if names:
                    return names[-1]  # letzter gequoteter String = Ordnername
    # Fallbacks (Gmail-Standard zuerst)
    for cand in ["[Gmail]/Drafts", "[Google Mail]/Drafts", "Drafts"]:
        typ, _ = imap.select(f'"{cand}"')
        if typ == "OK":
            imap.close()
            return cand
    return "Drafts"


def build_message(to_list, subject, body_text, attachments, from_addr, from_name):
    msg = EmailMessage()
    msg["From"] = f"{from_name} <{from_addr}>" if from_name else from_addr
    msg["To"] = ", ".join(to_list)
    msg["Subject"] = subject
    msg["Date"] = formatdate(localtime=True)
    msg.set_content(body_text)  # text/plain, utf-8
    for path in attachments:
        if not os.path.isfile(path):
            sys.exit(f"FEHLER: Anhang nicht gefunden: {path}")
        ctype, _ = mimetypes.guess_type(path)
        maintype, subtype = (ctype.split("/", 1) if ctype else ("application", "octet-stream"))
        with open(path, "rb") as f:
            data = f.read()
        msg.add_attachment(data, maintype=maintype, subtype=subtype, filename=os.path.basename(path))
    return msg


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--to", required=True, action="append")
    ap.add_argument("--subject", required=True)
    ap.add_argument("--body-file", required=True)
    ap.add_argument("--attach", action="append", default=[])
    ap.add_argument("--from-name", default=None)
    args = ap.parse_args()

    addr = os.environ.get("GMAIL_ADDRESS")
    pw = os.environ.get("GMAIL_APP_PASSWORD")
    if not addr or not pw:
        sys.exit("FEHLER: GMAIL_ADDRESS und GMAIL_APP_PASSWORD als Umgebungsvariablen setzen.")
    pw = pw.replace(" ", "")  # App-Passwörter werden oft mit Leerzeichen angezeigt

    with open(args.body_file, "r", encoding="utf-8") as f:
        body_text = f.read()

    msg = build_message(args.to, args.subject, body_text, args.attach, addr, args.from_name)

    try:
        imap = imaplib.IMAP4_SSL("imap.gmail.com", 993)
        imap.login(addr, pw)
    except imaplib.IMAP4.error as e:
        sys.exit(f"FEHLER Login: {e} — App-Passwort korrekt? IMAP aktiviert? 2-Faktor an?")

    folder = find_drafts_folder(imap)
    typ, resp = imap.append(
        f'"{folder}"', "(\\Draft)", imaplib.Time2Internaldate(time.time()), msg.as_bytes()
    )
    imap.logout()

    if typ == "OK":
        names = ", ".join(os.path.basename(p) for p in args.attach)
        print(f"OK draft angelegt in {folder} | an: {', '.join(args.to)} | Anhänge: {names}")
    else:
        sys.exit(f"FEHLER APPEND: {typ} {resp}")


if __name__ == "__main__":
    main()
