# Instructions for Claude

## Internet reading: use Agent Reach

Use [Agent Reach](https://github.com/Panniantong/agent-reach) (`agent-reach`) as the
default way to search and read the internet: web pages, web search, GitHub, V2EX,
YouTube, Bilibili, Reddit, X and the other platforms it supports.

- At the start of a session, check it is installed: `agent-reach version`.
  If the command is missing, install it (never from PyPI, only this GitHub URL):
  ```bash
  uv tool install https://github.com/Panniantong/Agent-Reach/releases/latest/download/agent-reach.zip
  agent-reach setup
  ```
  If `agent-reach` is still not found, add `$HOME/.local/bin` to `PATH`.
- `agent-reach channels` lists channels and actions; `agent-reach read <url>` reads any link;
  `agent-reach <channel> <action> [args]` for the rest. Output is JSON: check `ok`,
  read `items`, and follow `error.hint` on failure.
- Fall back to the built-in web tools only when Agent Reach fails for a link.
- Agent Reach is read-only. Never ask the user for passwords; keys are entered by the
  user with `agent-reach configure <key>` in their own terminal.

Known limits in cloud sessions: YouTube refuses requests from cloud servers, and
Bilibili's tool does not go through the session's proxy, so both fail here.
Platforms that need a login (X, Xiaohongshu, Instagram and others) need a browser
login on the user's own computer.
