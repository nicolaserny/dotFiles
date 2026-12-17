# My config files

- .bashrc
- .zshrc
- brew dump
- nvim lua configuration

## Ghostty

Config modelled on the iTerm2 Default profile, for a French AZERTY keyboard.
See `ghostty/config.ghostty`.

```sh
ln -s "$PWD/ghostty" ~/.config/ghostty
```

## Agent status in tmux

Shows the state of Kiro CLI, Claude Code and OpenCode agents in tmux, like
[herdr](https://github.com/ogulcancelik/herdr):

| Colour | State   | Meaning                                  |
| ------ | ------- | ---------------------------------------- |
| red    | blocked | waiting for you to approve a tool call   |
| yellow | working | running                                  |
| blue   | done    | finished, and you haven't looked yet     |
| green  | idle    | finished and seen                        |

- Each window gets a dot for its most urgent agent (blocked, done, working, idle).
- The right of the status bar counts agents per state across all sessions.
- `prefix + a` opens a picker of all agents, blocked first, to jump to one.
- A sound plays when an agent becomes blocked, and another when it finishes in
  a pane you aren't looking at. Change them, or set them to `none`, with
  `@agent_blocked_sound` and `@agent_done_sound` in `tmux/.tmux.conf`.

Each agent calls `~/.local/scripts/tmux-agent-status` from its own hook system,
which stores the state on the tmux pane (`@agent_status`). Outside tmux the
hooks do nothing.

| Agent       | Hook file in this repo                         | Installed at                     |
| ----------- | ---------------------------------------------- | -------------------------------- |
| Kiro CLI    | `kiro/hooks/tmux-agent-status.json`            | `~/.kiro/hooks/` (symlinked dir) |
| Claude Code | `claude/tmux-agent-status.hooks.json`          | merged into `~/.claude/settings.json` |
| OpenCode    | `opencode/plugins/tmux-agent-status.js`        | `~/.config/opencode/plugins/` (symlinked dir) |

### Install on a new machine

Requires tmux 3.3+, `fzf` and `jq`. Run from the root of this repo:

```sh
DOTFILES="$PWD"

# tmux config and the status script
ln -s "$DOTFILES/tmux/.tmux.conf" ~/.tmux.conf
mkdir -p ~/.local && ln -s "$DOTFILES/.local/scripts" ~/.local/scripts

# Kiro CLI (V3 engine). Kiro skips symlinked hook files, so link the folder.
# If ~/.kiro/hooks already has files, move them into kiro/hooks/ first.
ln -s "$DOTFILES/kiro/hooks" ~/.kiro/hooks

# OpenCode. Same idea: link the plugins folder.
mkdir -p ~/.config/opencode && ln -s "$DOTFILES/opencode/plugins" ~/.config/opencode/plugins

# Claude Code. settings.json holds credentials, so it is not in this repo;
# merge the hooks into it instead (keeps a backup).
f=~/.claude/settings.json
[ -f "$f" ] || echo '{}' > "$f"
cp "$f" "$f.bak"
jq -s '.[0] * .[1]' "$f.bak" "$DOTFILES/claude/tmux-agent-status.hooks.json" > "$f"

tmux source ~/.tmux.conf
```

The Claude merge replaces any hook lists you already had for the same events
(`SessionStart`, `Stop`, ...). If you have some, merge those by hand.

Restart running agents so they load the hooks.

### Use it in a single project only

To enable it for one repo instead of globally, copy the hook files into that
repo rather than your home directory:

- Kiro CLI: `.kiro/hooks/tmux-agent-status.json`
- Claude Code: the `hooks` block into `.claude/settings.json` (or `.claude/settings.local.json` to keep it out of git)
- OpenCode: `.opencode/plugins/tmux-agent-status.js`

The script itself still has to be at `~/.local/scripts/tmux-agent-status`.

### Debugging

Start an agent with `TMUX_AGENT_STATUS_LOG=/tmp/tas.log` set to log every
event the script receives.
