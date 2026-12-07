# Br9lo deployment guide — REPUBLIK ROLEPLAY

This guide matches the current `rebuild-from-zero` milestone in this repository.

## Important compatibility rule

The current gamemode uses the built-in SA-MP SQLite API. It does not include or call MySQL, Discord Connector, SampVoice, Streamer, sscanf, Pawn.CMD, SKY, Whirlpool, crashfix, or any custom filterscript. Do not load the plugin and filterscript list from an older server package with this clean rebuild.

For the first boot, keep both configuration entries empty:

```ini
filterscripts
plugins
```

This is intentional. Adding unrelated plugins does not add features to this gamemode and creates extra compatibility variables. Add a plugin only in a separate change after the gamemode has code that uses it and its exact Linux build/dependencies have been verified.

## Server connection address

Current public connection endpoint: `45.154.98.154:7803` (SA-MP UDP). The IP address is the host endpoint players enter in the SA-MP client; the `server.cfg` controls the listening port, so it must contain `port 7803`.

## Minimal Br9lo configuration

Use this as a starting point, the assigned UDP allocation is `7803` for the current REPUBLIK ROLEPLAY endpoint. Set `port 7803`; change it only if Br9lo later assigns a different port.

```ini
echo Executing REPUBLIK ROLEPLAY...
lanmode 0
hostname REPUBLIK ROLEPLAY | Indonesian Roleplay
gamemode0 republik 1
filterscripts
plugins
announce 1
query 1
weburl https://github.com/Faisalsal6/king-alow
language Indonesian
maxplayers 50
maxnpc 0
port 7803
rcon 0
rcon_password CHANGE_THIS_TO_A_UNIQUE_RANDOM_VALUE
sleep 5
```

Notes:
- `maxplayers 50` is a conservative starting point, not a tested capacity claim. Increase only after the host allocation and load tests support it.
- `rcon 0` keeps remote console disabled. Replace the RCON placeholder anyway so the server does not use a default password if that setting is ever changed. Never commit a real password to GitHub.
- Do not add `mysql_static.so` for this milestone; the gamemode creates/uses `scriptfiles/republik.db` through built-in SQLite.
- Do not add `discord_bot_token` unless a separately installed plugin explicitly documents that setting. Never put a real bot token in a public repository.
- Use only the port Br9lo assigned. The standard SA-MP config uses `port`; do not add custom keys such as `sv_port` unless Br9lo's own instructions require them.
- Confirm `scriptfiles/` exists and is writable by the server process.

## Correct upload procedure

1. Open the latest successful **Pawn build** workflow run for branch `rebuild-from-zero`.
2. Download the `republik-roleplay-amx` artifact from that exact run.
3. Extract `gamemodes/republik.amx` and upload it to the hosting folder `gamemodes/`.
4. Upload/retain the repository's `server.cfg` only after setting the assigned hosting port and a unique non-default RCON password.
5. Preserve `scriptfiles/republik.db` between restarts. Back it up before replacing a gamemode or running any migration.
6. Start the server and inspect the complete fresh `server_log.txt`.

## Expected startup markers

The current gamemode should report these messages after a successful SQLite startup:

```text
[REPUBLIK] Database SQLite siap.
[REPUBLIK] Auto-save akun aktif setiap 5 menit.
[REPUBLIK] Gamemode bersih berhasil dimuat.
```

The SA-MP server should then finish its startup and report its vehicle-model count / listening state. If the log stops before these messages, capture the complete log from the first startup line through the final line. A line saying plugins loaded is not proof that the gamemode loaded.

## Diagnosing plugin-count mismatches

The previously shared legacy configuration lists 11 plugins:
`crashdetect`, `crashfix`, `discord-connector`, `whirlpool`, `sampvoice`, `pawncmd`, `SKY`, `sscanf`, `streamer`, `mysql_static`, and `nativechecker`.

A log saying only 10 plugins loaded means the log/configuration pair needs inspection; it does not identify which plugin failed unless the preceding per-plugin lines are available. For this clean rebuild, the recommended first-boot configuration loads zero third-party plugins, so this mismatch is removed from the initial diagnosis.

## What CI proves — and what it does not

GitHub Actions compiles the Pawn gamemode and runs Python SQLite/schema/migration regression tests. It does not start a Br9lo server, execute the Pawn gamemode in a live SA-MP process, verify the host port, or test Android/PC clients. Complete `QA_CHECKLIST.md` on a private hosting instance before public release. Never claim crash-free or production-ready based only on a successful compile.
