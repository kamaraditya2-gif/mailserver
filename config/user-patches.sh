#!/bin/bash
# ============================================================
# User Patches — DSCMAIL Mailserver
# Jalankan otomatis saat container startup
# ============================================================

# --- Virtual Alias: Dual Delivery ---
# Email ke kama@dscmail.marketplace.daddys-sporthub.com akan disimpan di mailbox lokal
# dan juga diforward ke kama.raditya@gmail.com
ALIAS_LINE="kama@dscmail.marketplace.daddys-sporthub.com    kama@dscmail.marketplace.daddys-sporthub.com, kama.raditya@gmail.com"
VIRTUAL_FILE="/etc/postfix/virtual"

if ! grep -qF "${ALIAS_LINE}" "${VIRTUAL_FILE}" 2>/dev/null; then
    echo "${ALIAS_LINE}" >> "${VIRTUAL_FILE}"
    postmap "${VIRTUAL_FILE}" || true
    postfix reload || true
fi
