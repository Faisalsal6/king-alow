# Br9lo deployment status

Latest guarded deployment: commit `3f425cb34e9ad2409ca7f1f6f1cdd5763740f97f`.

- Pawn regression tests and compilation: passed.
- Previous production AMX backup: created and verified in `/gamemodes`.
- New `/gamemodes/republik.amx`: uploaded and file size verified (2,747,848 bytes).
- Graceful restart: intentionally skipped. Br9lo reported server state `starting`; the workflow refuses to issue another restart while startup is not healthy.
- Public SA-MP UDP query from GitHub runner: responded as `REPUBLIK ROLEPLAY | Indonesian Roleplay`, 0/1000 players. This does not prove that login or Android/mobile-carrier connectivity works.

Next diagnostic step: read Br9lo resource state, allocation for UDP 7803, and startup/login/spawn logs. Do not force another restart until the host reports a healthy running state and the reason for the prolonged startup is understood.

Never store API keys, RCON passwords, or player database files in this repository.
