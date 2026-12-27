#!/usr/bin/env python3
"""Uji kirim (587 + STARTTLS) dan terima (993). Jalankan di int-mail."""
import imaplib, smtplib, ssl, time
from email.message import EmailMessage

HOST, PW = "int-mail.gresik.id", "Skills39!"
ctx = ssl.create_default_context()

for dari, ke in (("budi", "boaz"), ("boaz", "budi")):
    alamat = {"budi": "budi.sudarsono@gresik.id", "boaz": "boaz.salossa@gresik.id"}
    m = EmailMessage()
    subjek = f"tes-{dari}-{int(time.time())}"
    m["From"], m["To"], m["Subject"] = alamat[dari], alamat[ke], subjek
    m.set_content("halo")
    with smtplib.SMTP(HOST, 587, timeout=15) as s:
        s.starttls(context=ctx)
        s.login(dari, PW)
        s.send_message(m)
    time.sleep(3)
    with imaplib.IMAP4_SSL(HOST, 993, ssl_context=ctx) as i:
        i.login(ke, PW)
        i.select("INBOX")
        _, data = i.search(None, "SUBJECT", f'"{subjek}"')
        print(f"{dari} -> {ke}:", "OK" if data[0] else "GAGAL")
