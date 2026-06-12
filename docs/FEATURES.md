# Features

Flat inventory of what eco-replay ships today.

## C# Eco mod

- Implements `IGameActionAware` and receives every `GameAction` Eco fires through `ActionUtil.ActionPerformed`.
- Appends one row per action to SQLite at `Storage/EcoReplay.db` (WAL mode, indexed on `unix_time`, `action_type`, `citizen`).
- Extracts `action_type`, `citizen`, `unix_time` / `game_time`, and a best-effort flat `body_json` of the action's other properties.
- Uses `Microsoft.Data.Sqlite` with a bundled Linux-native SQLite, so it runs on Linux Eco servers without a Windows interop dance.
- Rides Eco's existing `Storage/Backup/*` loop for free.

## JSON API (served by the mod)

- `GET /api/v1/events` - list events. Query params: `citizen`, `type`, `limit` (≤1000), `since` (unix seconds).
- `GET /api/v1/events/stats` - returns `{ ready, total }`.

## FastAPI web app

- Reads the mod's `GET /api/v1/events` endpoint via `UPSTREAM_URL` and renders a filterable HTMX/Tailwind UI.
- Mock mode (no `UPSTREAM_URL`) returns canned events so the UI can be developed without a running Eco server.

## See also

- [README.md](../README.md) - human-facing intro and quick start.
- [AGENTS.md](../AGENTS.md) - per-repo agent operating rules.
- [.coily/coily.yaml](../.coily/coily.yaml) - allowlisted dev commands.

Cross-reference convention from [coilysiren/agentic-os#59](https://github.com/coilyco-flight-deck/agentic-os/issues/59).
