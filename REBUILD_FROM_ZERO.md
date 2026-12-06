# REPUBLIK ROLEPLAY — Clean Rebuild

This branch starts a fresh, minimal SA-MP gamemode instead of continuing the previous roleplay implementation.

## Runtime target
- SA-MP 0.3.7 R2 compatible server
- Linux host (Br9lo/Pterodactyl-style panel)
- Pawn gamemode: `gamemodes/republik.pwn`
- Built-in SQLite database: `republik.db`
- No third-party plugins or filterscripts are required by this first milestone

## First milestone
- Clean server startup
- Account registration and login dialogs
- Password hashing with the SA-MP `SHA256_PassHash` native and a per-account salt
- SQLite account persistence
- Basic spawn, `/help`, and `/stats` commands

## Build
Compile with the Pawn compiler that matches the server package:

```powershell
.\pawno\pawncc.exe .\gamemodes\republik.pwn -i.\pawno\include -o.\gamemodes\republik.amx
```

Upload the resulting `gamemodes/republik.amx` to the hosting file manager. The source file alone is not executable by the SA-MP server.

## Hosting setup
1. Set the server startup file to `samp03svr` as required by the host egg.
2. Use `server.cfg.example` as the template for `server.cfg`. Replace the port with the allocation assigned by your hosting panel.
4. Keep `gamemode0 republik 1`.
5. Keep `plugins` and `filterscripts` empty for this first milestone.
6. Start the server and check `server_log.txt` for the clean rebuild startup messages.

## Important
A GitHub commit only stores source/configuration. It does not compile the Pawn source, upload the AMX to Br9lo, or prove that the server has been tested in-game. Compile with the target compiler and test on a private server before opening it publicly.

Password-security note: the built-in SA-MP SHA-256 password native is retained for compatibility with the legacy SA-MP runtime. It is not a slow password-hashing scheme such as bcrypt/Argon2; treat this as a compatibility baseline, not the final standard for a public production account system. Do not reuse passwords from other services.

Password-security note: the built-in SA-MP SHA-256 password native is retained for compatibility with the legacy SA-MP runtime. It is not a slow password-hashing scheme such as bcrypt/Argon2; treat this as a compatibility baseline, not the final standard for a public production account system. Do not reuse passwords from other services.

The old implementation remains available on the original `main` branch. This `rebuild-from-zero` branch is isolated so the previous project is not overwritten.
