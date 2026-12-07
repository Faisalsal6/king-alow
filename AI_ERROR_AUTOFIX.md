# AI error monitor and repair

The GitHub Actions workflow checks the recent Br9lo server log every 15 minutes and checks failed main-branch Pawn build/test runs. It sends only matching error lines and small nearby Pawn source excerpts to the OpenAI Responses API.

Automatic repairs are limited to gamemodes/republik.pwn. Every proposed patch must apply cleanly, pass the existing Python regression suite, and compile with the pinned sampctl release before the workflow commits it and uploads the AMX. The workflow checks the public SA-MP endpoint before deployment. It restarts only when the server reports zero players; otherwise it leaves the uploaded AMX in place and retries the restart on a later monitor run.

The model cannot execute shell commands or modify workflows, server configuration, account databases, or credentials. If it cannot justify a small safe fix, or checks fail twice, it leaves the server files untouched and records the diagnosis. Error fingerprints are throttled for six hours to avoid repeated API calls.

## Required GitHub settings

Add a repository Actions secret named OPENAI_API_KEY in Settings → Secrets and variables → Actions. Do not put the key in this repository or send it in chat. The workflow uses the OpenAI Responses API and defaults to model gpt-6.2-astra; an Actions variable named OPENAI_MODEL can override that default.

The existing BR9LO_API_KEY and BR9LO_SFTP_PASSWORD secrets must remain configured. In Settings → Actions → General, allow the workflow GITHUB_TOKEN to read and write repository contents so a validated repair can be committed to main.

## Coverage limits

The monitor catches recognized runtime, database, startup, login/spawn, and Pawn build/test error patterns. It cannot guarantee detection of every gameplay or client-side problem. The current GitHub repository does not contain a credential for OPENAI_API_KEY, so AI diagnosis and repair stay inactive until that secret is added.
