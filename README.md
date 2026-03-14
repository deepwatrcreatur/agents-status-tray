# agents-status-tray

Linux StatusNotifier tray app for local coding-agent status.

Current adapters:

- Claude Code: OAuth usage windows, reset times, extra credits
- Codex CLI: login status, auth mode, local session count
- Gemini CLI: active account, local session count
- Cursor Agent: login status
- GitHub Copilot CLI: last logged-in user, local session count
- Generic installed/missing detection for other agents

The app is Linux desktop specific. It is not Nix-specific; Nix packaging lives in this repo only as a convenience.

## Run with Nix

```bash
nix run . -- --config ./examples/config.json
```

## Config

The app reads JSON from `AGENTS_STATUS_TRAY_CONFIG` or `~/.config/agents-status-tray/config.json`.

Example:

```json
{
  "refresh_interval_seconds": 90,
  "claude_cache_ttl_seconds": 60,
  "agents": [
    { "id": "claude", "name": "Claude Code", "command": "claude" },
    { "id": "codex", "name": "Codex CLI", "command": "codex" }
  ]
}
```
