import os
import smtplib
from email.message import EmailMessage


def enviar_codigo_recuperacao(destino, codigo):
    host = os.getenv("SMTP_HOST")
    if not host:
        print(f"[DEV] Código de recuperação de senha para {destino}: {codigo}")
        return

    usuario = os.getenv("SMTP_USER") or ""
    mensagem = EmailMessage()
    mensagem["Subject"] = "IntelligenceCar - código de recuperação de senha"
    mensagem["From"] = os.getenv("SMTP_FROM") or usuario
    mensagem["To"] = destino
    mensagem.set_content(
        f"Seu código de recuperação é: {codigo}\n\n"
        "Ele vale por 15 minutos. Se você não pediu isso, ignore este e-mail."
    )

    porta = int(os.getenv("SMTP_PORT") or "587")
    with smtplib.SMTP(host, porta, timeout=10) as servidor:
        servidor.starttls()
        servidor.login(usuario, os.getenv("SMTP_PASSWORD") or "")
        servidor.send_message(mensagem)
