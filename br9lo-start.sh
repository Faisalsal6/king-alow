#!/usr/bin/env bash
# Safe Br9lo startup for the clean REPUBLIK ROLEPLAY build.
# Invoke with: bash ./br9lo-start.sh
set -Eeuo pipefail

CONFIG_FILE="./server.cfg"
SERVER_FILE="./samp03svr"
GAMEMODE_FILE="./gamemodes/republik.amx"

SERVER_PORT="${SERVER_PORT:-7803}"
MAX_PLAYERS="${MAX_PLAYERS:-50}"

log() { printf '[REPUBLIK-STARTUP] %s\n' "$*"; }
fail() { printf '[REPUBLIK-STARTUP][ERROR] %s\n' "$*" >&2; exit 1; }

while [[ -f .installing ]]; do
    log "Menunggu proses instalasi Br9lo selesai..."
    sleep 2
done

[[ -x "$SERVER_FILE" || -f "$SERVER_FILE" ]] || fail "Executable samp03svr tidak ditemukan."
[[ -f "$CONFIG_FILE" ]] || fail "server.cfg tidak ditemukan."
[[ -s "$GAMEMODE_FILE" ]] || fail "gamemodes/republik.amx tidak ada atau kosong. Build dan upload AMX terlebih dahulu."

[[ "$SERVER_PORT" =~ ^[0-9]+$ ]] || fail "SERVER_PORT harus berupa angka."
(( SERVER_PORT >= 1 && SERVER_PORT <= 65535 )) || fail "SERVER_PORT di luar rentang 1-65535."
[[ "$MAX_PLAYERS" =~ ^[0-9]+$ ]] || fail "MAX_PLAYERS harus berupa angka."
(( MAX_PLAYERS >= 1 )) || fail "MAX_PLAYERS minimal 1."
if (( MAX_PLAYERS > 50 )); then
    log "MAX_PLAYERS dari panel adalah ${MAX_PLAYERS}; dibatasi ke 50 untuk boot awal yang konservatif."
    MAX_PLAYERS=50
fi

# Keep one original backup; never overwrite it on later starts.
if [[ ! -e "${CONFIG_FILE}.br9lo-backup" ]]; then
    cp -p "$CONFIG_FILE" "${CONFIG_FILE}.br9lo-backup"
    log "Backup awal dibuat: server.cfg.br9lo-backup"
fi

# Require the intended clean gamemode directive; do not silently invent it.
grep -Eq '^[[:space:]]*gamemode0[[:space:]]+republik[[:space:]]+1([[:space:]]|$)' "$CONFIG_FILE" \
    || fail "server.cfg harus berisi: gamemode0 republik 1"

set_config_value() {
    local key="$1"
    local value="$2"
    if grep -Eiq "^[[:space:]]*${key}[[:space:]]+" "$CONFIG_FILE"; then
        sed -i -E "s/^[[:space:]]*${key}[[:space:]]+.*/${key} ${value}/I" "$CONFIG_FILE"
    else
        printf '%s %s\n' "$key" "$value" >> "$CONFIG_FILE"
    fi
}

set_config_value "port" "$SERVER_PORT"
set_config_value "maxplayers" "$MAX_PLAYERS"

chmod +x "$SERVER_FILE"
log "Port game: $SERVER_PORT"
log "Batas pemain: $MAX_PLAYERS"
log "Gamemode: $GAMEMODE_FILE"
log "Plugin dan filterscript tidak diubah oleh script ini."
log "Menjalankan SA-MP server..."
exec "$SERVER_FILE"
