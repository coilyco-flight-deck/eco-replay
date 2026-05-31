# Agent instructions

Per-repo operating rules for eco-replay. See [README.md](README.md) for the human-facing pitch and quick start.

## Scope

Player-action recorder for an Eco server. A C# Eco mod logs every `GameAction` to SQLite, and a FastAPI web app browses that data over the mod's JSON API.

## Project shape

- `mod/src/` - the C# Eco mod. Implements `IGameActionAware`, appends rows to `Storage/EcoReplay.db`, and serves `GET /api/v1/events`.
- `src/eco_replay/` - the FastAPI web app. Reads the mod's JSON endpoint and renders a filterable HTMX/Tailwind UI. Mock mode (no `UPSTREAM_URL`) returns canned events.
- `tests/` - pytest suite for the web app.

## Repo boundaries

The mod is the source of truth, the web app is the view. The web app never writes the database. Eco game source and reference assemblies are external read-only background, not vendored here.

## Commands

Route every dev verb through coily, which reads [.coily/coily.yaml](.coily/coily.yaml). The lockdown denies bare `make` / `uv` / `python`. Common verbs:

```
coily test          # pytest
coily lint          # ruff check + format check
coily format        # ruff fixes + format in place
coily build-native  # uv lock + uv sync
coily run-native    # run the FastAPI server on port 4200
coily build-mod     # compile the C# Eco mod (Release)
coily install-mod   # stage the mod into the live EcoServer
```

## Validation

Run `coily test` and `coily lint` before committing. Run `pre-commit run --all-files` and fix every violation. Never commit with `--no-verify`.

## Safety

Secrets and opaque ids go in SSM, never inline. Describe Eco game behavior in your own words rather than pasting upstream game source. This repo is public, so keep commits, PRs, and docs public-safe.

## Cross-repo contracts

Same mod-is-source-of-truth pattern as the sibling `eco-jobs-tracker`. The web app depends only on the mod's `GET /api/v1/events` JSON shape (`action_type`, `citizen`, `unix_time`, `game_time`, `body_json`).

## Release

No automated release. Changes land on `main` via PR with pre-commit clean. Mod deploys are manual via `coily install-mod` + `coily restart-eco` against the live EcoServer.

## Agent rules

Run tests, linters, and builds without asking and fix failures. Make bigger coherent changes over many tiny permission loops. File follow-ups rather than blocking on out-of-scope drift.

## See also

- [README.md](README.md) - human-facing intro and quick start.
- [docs/FEATURES.md](docs/FEATURES.md) - flat inventory of what ships today.
- [.coily/coily.yaml](.coily/coily.yaml) - allowlisted dev commands.

Cross-reference convention from [coilysiren/agentic-os#59](https://github.com/coilyco-flight-deck/agentic-os/issues/59).
