# Br9lo deployment procedure

This repository deploys the compiled `gamemodes/republik.amx` through the protected GitHub Actions workflow in `.github/workflows/pawn-build.yml`.

## Controlled deployment

A commit to `main` containing `[safe-restart]` in its commit message triggers the following sequence:

1. Run the complete Python regression suite for login, spawn, GPS, and HUD.
2. Compile the gamemode with the pinned Pawn toolchain.
3. Back up the existing production AMX and verify the backup.
4. Upload the newly compiled AMX and verify the uploaded file size.
5. Request a graceful restart only if Br9lo reports the server as running, the public SA-MP query identifies REPUBLIK ROLEPLAY, and the player count is zero.
6. Verify recovery after the restart. If any safety check fails, do not force a restart.

A successful upload alone does not prove the live server restarted or that Android/PC gameplay works. Confirm the Actions deployment logs and then test login, spawn, HUD, and reconnect from real clients.

Never store API keys, RCON passwords, or player database files in this repository.
