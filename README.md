# build-scripts

Server bootstrap tooling.

## ubuntu-server-setup.sh

Interactive Ubuntu server configuration tool for dev / test / production boxes.

On launch it prints a configuration overview (hostname, interfaces, gateway, DNS,
Docker status, SSH keys) then shows a menu:

1. Modify IP address / subnet / gateway (via netplan)
2. Modify DNS servers (via netplan)
3. Update hostname
4. Install essential networking tools (net-tools, dnsutils, tcpdump, nmap, etc.)
5. Install Docker & Docker Compose (official convenience script)
6. Add an SSH public key (to the invoking user's account and root)
7. Generate a local SSH key pair (ed25519 or rsa)
8. Print SSH public key(s) to the screen
9. Set up insecure Docker registries (`/etc/docker/daemon.json`)
10. Deploy a Woodpecker CI agent container — asks for environment
    (Development/Test/Production) and folds it into the agent hostname
    (e.g. `dev-`, `test-`, `prd-` prefix)
11. CI/CD health check — system (disk, memory, OOM, clock sync, gateway, DNS),
    Docker daemon, registry reachability (catches "server gave HTTP response to
    HTTPS client" and x509 errors, optional login test) and Woodpecker agent
    (state, restarts, server reachability, packet loss, disconnect/auth log patterns)
12. Custom two-line bash prompt — exit status (✔/✘), time, venv, user@host:dir,
    git branch with `*` when dirty. Installs to `~/.bash_prompt` (sourced from
    `~/.bashrc`) for the invoking user; the same option removes it
13. Install CLI productivity tools — fzf (Ctrl+R fuzzy history), tmux, btop
14. Download a local copy of the latest script — asks where to save it (Desktop,
    user home, the current directory, or a custom path) and sets ownership to the invoking user. The script is saved inside a
    `build-scripts` folder at that location
15. Restrict SSH logins to specific source IPs / subnets (IPv4 or IPv6) — writes
    `/etc/ssh/sshd_config.d/00-restrict-source.conf`, warns if an active SSH
    session falls outside the list; the same option removes it. Loopback is
    always allowed. This is enforced by sshd at login; the port stays open

Must be run as root (`sudo`). Netplan edits are backed up before being changed.

## Using fzf, tmux and btop

Install them with menu option 13.

### fzf (fuzzy finder)

Open a new shell after installing (or run `source ~/.bashrc`). Type a few
letters to narrow the list, `Enter` to pick, `Esc` to cancel.

| Command / key | Does |
|---|---|
| `Ctrl+R` | Search command history |
| `Ctrl+T` | Insert a file path into the current command |
| `Alt+C` | `cd` into a directory |
| `vim "$(fzf)"` | Pick a file and open it |

### tmux (sessions that survive SSH drops)

For keys starting with `Ctrl+B`: press it, release, then press the next key.

| Command / key | Does |
|---|---|
| `tmux new -s work` | Start a session named `work` |
| `Ctrl+B` `d` | Detach (programs keep running) |
| `tmux ls` | List sessions |
| `tmux attach -t work` | Return to the session |
| `Ctrl+B` `c` / `n` / `p` | New / next / previous window |
| `Ctrl+B` `%` / `"` | Split left-right / top-bottom |
| `Ctrl+B` arrow | Move between panes |
| `Ctrl+B` `z` | Zoom the current pane (repeat to undo) |
| `Ctrl+B` `[` | Scroll back (`q` to leave) |
| `exit` | Close the current pane |

### btop (resource monitor)

Run `btop`.

| Key | Does |
|---|---|
| `q` | Quit |
| `Esc` | Menu (options and help) |
| `f` | Filter processes |
| `e` | Process tree view |
| Left / Right | Change the sort column |
| `t` / `k` | Terminate / kill the selected process |
| `1` `2` `3` `4` | Show/hide CPU, memory, network, processes |

**"Terminal size too small"**: the window has fewer columns or rows than btop
needs (80x24 with all four boxes). Check with `stty size` (prints rows, then
columns). Enlarge the window, reduce the font size, zoom the tmux pane
(`Ctrl+B` `z`), or hide boxes with `1`-`4`.

## Running it on a server (one-liner)

```bash
mkdir -p ~/build-scripts && cd ~/build-scripts && curl -fsSL https://raw.githubusercontent.com/alisadatakhavi/build-scripts/main/bootstrap.sh -o bootstrap.sh && sudo bash bootstrap.sh
```

This downloads the small `bootstrap.sh` loader, which then fetches the
**latest** `ubuntu-server-setup.sh` from this repo and runs it with a real
terminal attached (menu prompts work correctly — don't pipe straight into
`bash` or stdin gets eaten by the pipe).

Keep `bootstrap.sh` around locally (e.g. in `~/bin/setup-server`) and just
re-run it whenever you want the newest version of the full script — it always
pulls fresh from GitHub.

## Updating the script

Edit `ubuntu-server-setup.sh`, commit, push to `main`. The next time anyone
runs `bootstrap.sh` they get the update automatically — no redistribution
needed.
