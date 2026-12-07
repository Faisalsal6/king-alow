#!/usr/bin/env bash
# Deterministic, conservative startup for REPUBLIK ROLEPLAY on Br9lo.
# Set the Br9lo Startup Command to: bash ./br9lo-start.sh
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

CONFIG_FILE="./server.cfg"
SERVER_FILE="./samp03svr"
GAMEMODE_FILE="./gamemodes/republik.amx"
SCRIPTFILES_DIR="./scriptfiles"

SERVER_PORT="${SERVER_PORT:-7803}"
MAX_PLAYERS="${MAX_PLAYERS:-1000}"
MAX_PLAYERS_LIMIT=1000

log() { printf '[REPUBLIK-STARTUP] %s\n' "$*"; }
fail() { printf '[REPUBLIK-STARTUP][ERROR] %s\n' "$*" >&2; exit 1; }

while [[ -f .installing ]]; do
    log "Menunggu proses instalasi Br9lo selesai..."
    sleep 2
done

[[ -f "$SERVER_FILE" ]] || fail "Executable samp03svr tidak ditemukan."
[[ -f "$CONFIG_FILE" ]] || fail "server.cfg tidak ditemukan."
[[ -s "$GAMEMODE_FILE" ]] || fail "gamemodes/republik.amx tidak ada atau kosong. Build dan upload AMX terlebih dahulu."

[[ "$SERVER_PORT" =~ ^[0-9]+$ ]] || fail "SERVER_PORT harus berupa angka."
(( SERVER_PORT >= 1 && SERVER_PORT <= 65535 )) || fail "SERVER_PORT di luar rentang 1-65535."
[[ "$MAX_PLAYERS" =~ ^[0-9]+$ ]] || fail "MAX_PLAYERS harus berupa angka."
(( MAX_PLAYERS >= 1 )) || fail "MAX_PLAYERS minimal 1."
if (( MAX_PLAYERS > MAX_PLAYERS_LIMIT )); then
    log "MAX_PLAYERS dari panel adalah ${MAX_PLAYERS}; dibatasi ke ${MAX_PLAYERS_LIMIT} untuk boot aman."
    MAX_PLAYERS="$MAX_PLAYERS_LIMIT"
fi

# Keep one original backup; never overwrite it on later starts.
if [[ ! -e "${CONFIG_FILE}.br9lo-backup" ]]; then
    cp -p "$CONFIG_FILE" "${CONFIG_FILE}.br9lo-backup"
    log "Backup awal dibuat: server.cfg.br9lo-backup"
fi

# Exactly one intended gamemode directive is required.
GAMEMODE_COUNT="$(grep -Eic '^[[:space:]]*gamemode0[[:space:]]+' "$CONFIG_FILE" || true)"
[[ "$GAMEMODE_COUNT" == "1" ]] || fail "server.cfg harus memiliki tepat satu direktif gamemode0 republik 1."
grep -Eiq '^[[:space:]]*gamemode0[[:space:]]+republik[[:space:]]+1([[:space:]]|$)' "$CONFIG_FILE" \
    || fail "server.cfg harus berisi: gamemode0 republik 1"

set_config_value() {
    local key="$1"
    local value="$2"
    if grep -Eiq "^[[:space:]]*${key}([[:space:]]|$)" "$CONFIG_FILE"; then
        sed -i -E "s/^[[:space:]]*${key}([[:space:]]|$).*/${key} ${value}/I" "$CONFIG_FILE"
    else
        printf '%s %s\n' "$key" "$value" >> "$CONFIG_FILE"
    fi
}

set_config_value "port" "$SERVER_PORT"
set_config_value "maxplayers" "$MAX_PLAYERS"

# This clean gamemode has no required plugins or filterscripts.
# Clear stale crashdetect/legacy entries rather than loading unverified binaries.
set_config_value "plugins" ""
set_config_value "filterscripts" ""

# sv_port was injected by the old panel command; it is not part of this setup.
sed -i -E '/^[[:space:]]*sv_port[[:space:]]+/Id' "$CONFIG_FILE"

mkdir -p "$SCRIPTFILES_DIR"
[[ -d "$SCRIPTFILES_DIR" && -w "$SCRIPTFILES_DIR" ]] || fail "Folder scriptfiles tidak dapat ditulis."

chmod +x "$SERVER_FILE"
[[ -x "$SERVER_FILE" ]] || fail "samp03svr tidak dapat dibuat executable."

# Record host facts before exec so an early ELF/loader failure leaves evidence
# even when the SA-MP process exits before writing server_log.txt.
DIAGNOSTIC_LOG="$SCRIPTFILES_DIR/br9lo-startup-diagnostics.log"
{
    printf '\n[%s] REPUBLIK startup preflight\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || printf 'time-unavailable')"
    printf 'Kernel architecture: %s\n' "$(uname -m 2>&1 || printf 'unavailable')"
    if command -v file >/dev/null 2>&1; then
        file "$SERVER_FILE" 2>&1 || true
    else
        printf 'file utility: unavailable\n'
    fi
} | tee -a "$DIAGNOSTIC_LOG"

if command -v ldd >/dev/null 2>&1; then
    LDD_OUTPUT="$(ldd "$SERVER_FILE" 2>&1 || true)"
    printf '%s\n' "$LDD_OUTPUT" | tee -a "$DIAGNOSTIC_LOG"
    if grep -Eiq '=>[[:space:]]*not found|not found
log "Port game: $SERVER_PORT (pastikan sama dengan alokasi UDP Br9lo)"
log "Batas pemain: $MAX_PLAYERS"
log "Gamemode: $GAMEMODE_FILE"
log "Plugins dan filterscripts: kosong (build bersih)"
log "Database lama tidak dihapus atau ditimpa."
log "Menjalankan SA-MP server..."
exec "$SERVER_FILE"
 <<< "$LDD_OUTPUT"; then
        MISSING_LIBRARIES="$(grep -Ei 'not found' <<< "$LDD_OUTPUT" | tr '\n' ';')"
        fail "Shared library samp03svr tidak ditemukan: $MISSING_LIBRARIES. Periksa $DIAGNOSTIC_LOG."
    fi
else
    log "PERINGATAN: ldd tidak tersedia; dependensi ELF tidak dapat diverifikasi otomatis."
    printf 'ldd utility: unavailable; shared-library check skipped\n' | tee -a "$DIAGNOSTIC_LOG"
fi

log "Validasi startup selesai."
log "Port game: $SERVER_PORT (pastikan sama dengan alokasi UDP Br9lo)"
log "Batas pemain: $MAX_PLAYERS"
log "Gamemode: $GAMEMODE_FILE"
log "Plugins dan filterscripts: kosong (build bersih)"
log "Database lama tidak dihapus atau ditimpa."
log "Menjalankan SA-MP server..."
exec "$SERVER_FILE"
