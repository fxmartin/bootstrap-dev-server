# Claude Code Dev Server

A single-command bootstrap that transforms a fresh Ubuntu 24.04 server into a fully hardened, Nix-powered development environment with Claude Code.

---

## Why a Remote Dev Server?

**Claude Code is CLI-first.** Unlike traditional IDEs with desktop apps, Claude Code runs entirely in the terminal. This creates an opportunity: *your development environment can live anywhere*.

I manage multiple MacBooks and found myself constantly context-switching between machines, losing track of where my latest code changes lived. The solution? A **persistent cloud dev server** that I can access from anywhere:

- **From my MacBook Pro** via Terminal or Ghostty
- **From my MacBook Air** when traveling light
- **From my iPad** via [Blink Shell](https://blink.sh/) on the couch or in a café
- **From any machine** with an SSH client

The server maintains the **single source of truth** for all my projects. No more "which laptop has the latest changes?" Every session picks up exactly where I left off.

### The Benefits

| Benefit | Description |
|---------|-------------|
| **Always Available** | Your dev environment is always on, always accessible |
| **Single Source of Truth** | All projects, all progress, one location |
| **Device Agnostic** | SSH from Mac, iPad, Linux, Windows—anything |
| **Persistent Sessions** | Mosh + herdr = sessions that survive disconnects |
| **Consistent Environment** | Same tools, same config, every time |
| **Cost Effective** | ~€5.50/month for a CX33 (less than two coffees) |

---

## Quick Start: Hetzner Cloud

The recommended approach is a Hetzner Cloud VPS. It's affordable, reliable, and the automated provisioning script handles everything.

### Prerequisites

```bash
# Install hcloud CLI
brew install hcloud jq    # macOS
# or: snap install hcloud && sudo apt install jq (Linux)

# The script will generate a dedicated SSH key if needed
```

### One Command Provisioning

```bash
# Download and run the provisioning script
curl -fsSL https://raw.githubusercontent.com/fxmartin/bootstrap-dev-server/main/hcloud-provision.sh -o hcloud-provision.sh
chmod +x hcloud-provision.sh
./hcloud-provision.sh
```

The script will:
1. Generate a dedicated SSH key (`~/.ssh/id_devserver`) if needed
2. Authenticate with Hetzner Cloud API (prompts for token)
3. Upload your SSH key
4. Create a server with Ubuntu 24.04 (CX33 by default)
5. Create your user account with sudo access
6. Run the full bootstrap script
7. Print connection instructions

To join the server to the agentic fleet (logins, the acm token, the aggregator peer and a smoke test),
follow the [fleet onboarding runbook](docs/fleet-onboarding.md).

### Connect and Start Coding

```bash
ssh myserver          # Uses the SSH config created by provisioning
claude                # Start Claude Code - the toolset is already on PATH
dev                   # Optional: enter the Nix dev shell
```

That's it. You're coding in the cloud.

---

## Hetzner Cloud Setup (Detailed)

### Provisioning Options

```bash
# Custom server name
./hcloud-provision.sh --name my-dev-server

# Different datacenter (US East for North America)
./hcloud-provision.sh --location ash

# Installation profiles (see Profiles section below)
./hcloud-provision.sh --profile dev   # Default: development environment only
./hcloud-provision.sh --profile nyx   # Nyx: dev + Clawdbot AI assistant
./hcloud-provision.sh --profile full  # Full: everything (dev + nyx)

# Default server (recommended for multi-agent Claude Code)
./hcloud-provision.sh --type cx33

# Larger server for heavier workloads
./hcloud-provision.sh --type cx43

# AMD server with more disk space
./hcloud-provision.sh --type cpx22

# Custom SSH port (default: 22)
./hcloud-provision.sh --ssh-port 22222

# GeoIP country whitelist (default: disabled)
./hcloud-provision.sh --geoip-countries "LU,FR,GR"

# Disable GeoIP blocking explicitly
./hcloud-provision.sh --no-geoip

# Auto-confirm (no prompts)
./hcloud-provision.sh --yes

# Skip bootstrap (just create server)
./hcloud-provision.sh --no-bootstrap

# List all your servers
./hcloud-provision.sh --list

# Rescale existing server to larger type (keeps data)
./hcloud-provision.sh --rescale dev-server --type cx33

# Delete a server
./hcloud-provision.sh --delete my-dev-server
```

### Available Locations

| Code | Location | Region | Best For |
|------|----------|--------|----------|
| `fsn1` | Falkenstein | Germany (EU) | Europe |
| `nbg1` | Nuremberg | Germany (EU) | Europe |
| `hel1` | Helsinki | Finland (EU) | Northern Europe |
| `ash` | Ashburn | Virginia (US) | US East Coast |
| `hil` | Hillsboro | Oregon (US) | US West Coast |
| `sin` | Singapore | Asia | Asia-Pacific |

### Server Types

**x86 Intel Gen3 (cost optimized, RECOMMENDED):**
| Type | vCPU | RAM | SSD | Monthly Cost |
|------|------|-----|-----|--------------|
| `cx23` | 2 | 4 GB | 40 GB | ~€3.50 |
| `cx33` | 4 | 8 GB | 80 GB | ~€5.50 ⭐ RECOMMENDED |
| `cx43` | 8 | 16 GB | 160 GB | ~€13.50 |
| `cx53` | 16 | 32 GB | 320 GB | ~€26.90 |

**x86 AMD Gen2 (more disk space):**
| Type | vCPU | RAM | SSD | Monthly Cost |
|------|------|-----|-----|--------------|
| `cpx22` | 2 | 4 GB | 80 GB | ~€7.00 |
| `cpx32` | 4 | 8 GB | 160 GB | ~€13.50 |
| `cpx42` | 8 | 16 GB | 320 GB | ~€26.90 |

**ARM Ampere (best value, ARM-compatible software only):**
| Type | vCPU | RAM | SSD | Monthly Cost |
|------|------|-----|-----|--------------|
| `cax11` | 2 | 4 GB | 40 GB | ~€3.85 |
| `cax21` | 4 | 8 GB | 80 GB | ~€7.25 |
| `cax31` | 8 | 16 GB | 160 GB | ~€13.95 |

**⚠️ Deprecated (unavailable after 2025-12-31):**
- Intel Gen1/Gen2: `cx11`, `cx22`, `cx32`, `cx42`, `cx52`
- AMD Gen1: `cpx11`, `cpx21`, `cpx31`, `cpx41`, `cpx51`

> **Recommendation**: Start with `cx33` for Claude Code multi-agent workflows. The 4 vCPU and 8GB RAM handles 5-8 parallel subagents smoothly (Explore, Plan, etc.), while CX23's 2 vCPU/4GB hits swap with 3+ concurrent agents. At only €2/month more (~€5.50 vs €3.50), it's the sweet spot for serious Claude Code usage. Use `cx23` only for single-agent work or budget constraints. Use AMD (`cpx22`) if you need more disk space, or ARM (`cax11`) for best value if your software supports ARM.

### Installation Profiles

The bootstrap system supports different installation profiles to customize what gets installed:

| Profile | Description | Use Case |
|---------|-------------|----------|
| **dev** (default) | Development environment only | Standard coding workflow with Claude Code |
| **nyx** | Nyx: AI assistant server | Clawdbot personal AI assistant (codename: Nyx) |
| **full** | Both dev + nyx | Complete setup with all features |

#### Nyx Profile: Personal AI Assistant

The `nyx` profile transforms your server into a Clawdbot-powered personal AI assistant accessible via Telegram, WhatsApp, Discord, and more.

**What Nyx Adds:**
- **Clawdbot** gateway installed via npm global
- **Node.js 22** (via NodeSource apt repository)
- **Tailscale** VPN for secure access
- **CLI tools**: ripgrep, jq, yt-dlp, rclone, gh, hcloud
- **Security enhancements**: rkhunter, logwatch, weekly security scans
- **Backup system**: Daily Dropbox sync (optional, requires rclone config)
- **Workspace**: `~/clawd/` with SOUL.md, USER.md, MEMORY.md files

**Usage:**
```bash
# Provision Nyx server
./hcloud-provision.sh --name nyx --profile nyx --type cx23

# After provisioning, configure Clawdbot
ssh nyx
export PATH=~/.local/share/npm-global/bin:$PATH
clawdbot setup
clawdbot configure --section channels
clawdbot gateway start

# Configure Dropbox backup (optional)
rclone config  # Create 'dropbox' remote
```

**Why "Nyx"?** Named after the Greek primordial goddess of night - a sharp, dry-witted familiar that's genuinely helpful without corporate polish. 🌙

### Environment Variables

```bash
# Skip interactive API token prompt
export HCLOUD_TOKEN="your-api-token"

# Customize defaults
export SERVER_NAME="my-server"
export SERVER_LOCATION="ash"
export SERVER_PROFILE="nyx"  # dev, nyx, or full
export SSH_USER="developer"

./hcloud-provision.sh
```

### Manual Setup via Console

If you prefer manual control, see [Manual Hetzner Setup](#appendix-a-manual-hetzner-setup).

---

## What Gets Installed

### Base Installation (All Profiles)

The bootstrap script transforms a bare Ubuntu 24.04 server into a complete dev environment:

### Security Hardening
- **SSH hardened**: Key-only auth, no root login, strong ciphers, configurable port
- **UFW firewall**: SSH and Mosh only, with rate limiting (blocks after 6 connections/30s)
- **GeoIP blocking**: Country-based whitelist via geoip-shell (nftables backend)
- **Fail2Ban**: 24-hour bans after 3 failed attempts
- **Unattended upgrades**: Automatic Ubuntu security patches (daily check, auto-reboot at 4am if needed, email on error)
- **Tailscale**: VPN mesh network for secure access from anywhere (bypass for GeoIP)
- **auditd**: System auditing with rules for identity, sudo, SSH, cron, and PAM changes
- **Kernel hardening**: sysctl settings for ICMP, SYN flood protection, martian logging
- **PAM hardening**: Empty passwords disallowed (nullok removed)
- **Daily security report**: Email summary of Fail2Ban, SSH, UFW, and audit events (7am daily)
- **node_exporter**: Prometheus metrics on the Tailscale IP only (port 9100), scraped by Prometheus on the NAS - see [Monitoring](#monitoring-node_exporter)
- **ntfy**: push server for acm's phone alerts on the Tailscale IP only (port 2586), auth on - see [acm fleet aggregator](#acm-fleet-aggregator-android-app)

### Development Environment
- **Default Nix profile**: the whole toolset (`packages.<system>.dev-env` in `flake.nix`) is installed into `~/.nix-profile`, so it is on PATH in logins, `ssh dev '<cmd>'`, systemd user services and herdr panes - no need to type `dev` first. The bootstrap installs it the first time, upgrades it on re-runs (a no-op when the flake is unchanged) and removes any hand-installed stray entries, logging each one
- **Claude Code** with auto-updates
- **sdlc controller + glab**: `glab` ships in the Nix profile; the `sdlc` controller is installed with `uv tool install` from a pinned `claude-code-config` tag (`SDLC_CONTROLLER_TAG` in `config/versions.env`, bumped by merge request) on a uv-managed Python 3.12, never a `/nix/store` interpreter, so Nix garbage collection cannot break it. Re-running with the same tag changes nothing; a new tag upgrades. Login shells and `ssh dev '<cmd>'` export `GITLAB_HOST=gitlab.test` - see [sdlc and GitLab](#sdlc-and-gitlab)
- **Herdr**: Agent multiplexer for coding agents (GitHub via `gh` CLI), pinned to 0.9.3 on x86_64-linux and run as a systemd user service
- **herdr on login**: an interactive `ssh dev` attaches to the running herdr server; leaving herdr returns to the plain login shell. See [Logging in](#logging-in-attaching-to-herdr)
- **acmd + acm**: the agentic-coding-monitor daemon and CLI come from a pinned flake input (in the Nix profile), run as a systemd user service, and show this server's agents and sdlc runs in the XPS overlay - see [acmd (agentic-coding-monitor)](#acmd-agentic-coding-monitor)
- **Weekly Nix updates**: Systemd timer applies `main` every Sunday at 3am - hard-resets the checkout to `origin/main`, builds `dev-env`, upgrades the profile (email summary). It never updates `flake.lock` itself, see [Updating Packages](#updating-packages-flakelock)

#### Python/FastAPI Stack
- Python 3.12, uv, pip, virtualenv
- Linting: ruff, black, isort, mypy, pylint
- Testing: pytest, pytest-asyncio, pytest-cov, httpx
- Debugging: ipython, rich
- Code quality: pre-commit

#### React/Frontend Stack
- Node.js 22 LTS
- Package managers: bun, pnpm
- TypeScript + typescript-language-server
- Linting/formatting: eslint, prettier

#### Nix Development
- nil (Nix LSP)
- nixfmt-rfc-style
- nix-tree, nix-diff

#### Shell Development
- shellcheck, shfmt, bats
- gcc (cgo, needed by `go test -race` in the sdlc fleet worker's Go preflight)

#### Containers
- Podman (rootless)
- podman-compose

#### General Development Tools
- Task runner: just
- File watcher: watchexec
- Code stats: tokei
- Syntax-aware diff: difftastic

#### CLI Productivity

**Modern Replacements** (token-efficient, better defaults):
- Search: `ripgrep` (grep), `fd` (find), `fzf` (fuzzy finder)
- File viewing: `bat` (cat), `eza` (ls), `tree`
- Text processing: `sd` (sed), `choose` (cut/awk)
- Disk usage: `dust` (du), `ncdu` (interactive du)
- HTTP: `xh` (curl), `httpie`
- Git: `lazygit`, `delta` (diff), `git-lfs`
- Data: `jq`, `yq`, `miller` (CSV/JSON), `csvkit`
- Shell: `zsh`, `starship`, `zoxide`, `direnv`, `tmux` (kept in the profile for one more cycle; no longer configured or auto-launched)
- Other: `websocat`, `glow` (markdown)

#### Editors
- Neovim, Helix

### Available Commands

| Command | Description |
|---------|-------------|
| `dev` | Enter full dev shell (same toolset as the profile) |
| `dm` | Minimal environment (Claude + basics) |
| `dp` | Python-focused environment |
| `dev-update` | Apply `origin/main` now: reset the checkout, build `dev-env`, upgrade the profile, then converge the sdlc controller to the tag pinned in `config/versions.env` (prints the commit applied) |
| `claude` | Start Claude Code |

### Modern CLI Tools Guide

The dev environment includes modern replacements for classic Unix tools. These tools are faster, have better defaults, and **save tokens** in Claude Code sessions by providing simpler syntax.

#### Text Processing

| Classic | Modern | Example |
|---------|--------|---------|
| `grep` | `rg` (ripgrep) | `rg "pattern"` - respects .gitignore by default |
| `find` | `fd` | `fd "\.py$"` vs `find . -name "*.py"` |
| `sed` | `sd` | `sd 'old' 'new' file` vs `sed -i 's/old/new/g' file` |
| `cat` | `bat` | `bat file` - syntax highlighting, line numbers |
| `ls` | `eza` | `eza -la` - icons, git status, better colors |
| `cut/awk` | `choose` | `echo "a b c" \| choose 0 2` vs `awk '{print $1, $3}'` |

#### Disk & Network

| Classic | Modern | Example |
|---------|--------|---------|
| `du` | `dust` | `dust` - visual tree, auto-sorted |
| `du` | `ncdu` | `ncdu` - interactive disk usage analyzer |
| `diff` | `delta` | `git diff` - structural, syntax-aware |
| `diff` | `difftastic` | `difft file1 file2` - AST-based diff |
| `curl` | `xh` | `xh get api.github.com/users/fx` - auto-formats JSON |

#### Quick Examples

```bash
# sd - Find & replace (intuitive regex)
sd 'foo' 'bar' file.txt              # Simple replacement
sd '(\w+)@' '$1+spam@' emails.txt    # Regex groups work naturally

# dust - Visual disk usage
dust                                 # Current directory, visual tree
dust -d 2 /var/log                   # Max depth 2

# choose - Column selection
ps aux | choose -f '\s+' 1 10        # Process name and memory
echo "foo bar baz" | choose 0 2      # First and third words

# xh - HTTP client
xh get api.github.com/users/fxmartin          # GET with JSON formatting
xh post httpbin.org/post name=fx city=Paris   # POST form data
xh put api.example.com/users/1 name=François  # PUT request

# bat - Cat with wings
bat file.py                          # Syntax highlighting
bat -pp file.py                      # Plain output (no decorations)
bat --diff file.py                   # Show git diff

# fd - Fast find
fd "\.md$"                           # Find markdown files
fd -e py -e js                       # Multiple extensions
fd -H config                         # Include hidden files
```

---

## Real-World Timing

Actual bootstrap timing from a CX33 server in Falkenstein (fsn1), December 2025:

| Phase | Description | Duration |
|-------|-------------|----------|
| 1 | Preflight & Base Packages | ~36s |
| 2 | Git & GitHub Setup | ~70s |
| 3 | Security Hardening | ~53s |
| 4 | Nix Installation | ~217s (3m 37s) |
| 5 | Monitoring and Alerts (node_exporter, ntfy) | ~15s |
| 6 | Final SSH Configuration | instant |
| **Total** | **Full bootstrap** | **~6-7 minutes** |

> **Note**: Phase 4 (Nix) takes the longest as it downloads and caches all development packages (~140 packages). Subsequent runs are much faster due to caching.

### SSH Disconnection During Bootstrap

The SSH connection may drop during Phase 3 (Security Hardening) due to firewall configuration or GeoIP blocking. **This is expected behavior** and the script is designed to handle it:

1. **Wait 30 seconds** for security services to stabilize
2. **Reconnect** via SSH:
   ```bash
   ssh your-server-name
   ```
3. **Re-run the bootstrap** (it's idempotent):
   ```bash
   cd ~/.local/share/bootstrap-dev-server
   ./bootstrap-dev-server.sh
   ```

The script detects what's already configured and skips completed steps. You'll see messages like:
- `GitHub CLI already installed`
- `SSH hardening already configured`
- `Firewall configured`

### Post-Bootstrap: Tailscale Authentication

Tailscale is installed but requires authentication. After bootstrap completes:

```bash
sudo tailscale up --advertise-tags=tag:trusted --accept-dns
```

`--accept-dns` lets `gitlab.test` resolve through the tailnet split DNS (needed by `glab` and `sdlc`).
This displays a URL to authenticate with your Tailscale account.

**Do not pass `--ssh`.** Tailscale SSH intercepts port 22 on the tailnet interface and
demands an interactive browser check on connect:

```
# Tailscale SSH requires an additional check.
# To authenticate, visit: https://login.tailscale.com/a/...
```

That breaks headless and scripted access. Without `--ssh`, port 22 on the tailnet reaches
normal `sshd` and your existing key works as it always has.

**`--advertise-tags` is not optional for an always-on server.** A node authenticated as a
user gets a node key that expires after **180 days**; when it does, the server silently
drops off the tailnet while remaining perfectly healthy on its public IP — so nothing
alerts you. A tagged node is owned by the tailnet rather than a user and its key never
expires.

The tag must match the tailnet policy's `tagOwners`: asking for a tag nobody owns logs the node
out (`NeedsLogin`). The live policy is documented in nix-install
`docs/apps/security/tailscale-acl.md`, which is the source of truth for tags and grants.

Override the default (`tag:trusted`) with `TAILSCALE_TAGS=tag:mytag`. If you have already authenticated
untagged, either re-run the command above or disable key expiry for the machine in the
admin console (**Machines → ⋯ → Disable key expiry**).

Check where you stand at any time:

```bash
tailscale status --json | jq '.Self.KeyExpiry'   # null on a tagged node
```

### Repairing a truncated checkout

Servers provisioned before this fix have a sparse checkout scoped to `.`, which
materialises only root-level files — `lib/`, `scripts/`, `config/`, `profiles/` and
`tests/` are missing, while `git status` still reports clean. Re-running the bootstrap
script repairs it automatically. To check by hand:

```bash
cd ~/.local/share/bootstrap-dev-server
git config --get core.sparseCheckout   # "true" means truncated
git sparse-checkout disable            # repair
```

### Restricting SSH to the Tailnet

Once Tailscale is working, SSH and Mosh can be closed on the public internet entirely:

```bash
SSH_TAILNET_ONLY=true ./bootstrap-dev-server.sh
```

UFW then allows port 22 and the Mosh range only on `tailscale0`. Mosh follows SSH because
a mosh session is bootstrapped over SSH.

**This is gated on a precondition, deliberately.** The script refuses to close public SSH
unless this node's Tailscale key can never expire — that is, the node is tagged, or key
expiry is disabled for it in the admin console:

```
[ERROR] SSH_TAILNET_ONLY=true but this node's Tailscale key can still expire
[ERROR] refusing to close public SSH - you would be locked out when it expires
```

The reason is concrete: an untagged node key expires after 180 days. If that happens while
public SSH is closed, the Hetzner web console is your only way back in. **Confirm you can
log into the Hetzner console before enabling this.**

Once connected, you can access your server via Tailscale IP which bypasses GeoIP restrictions:

```bash
# Get your server's Tailscale IP
tailscale ip -4   # Shows 100.x.x.x

# Connect from any device on your Tailnet
ssh fx@100.x.x.x
```

---

## Accessing from iPad with Blink Shell

[Blink Shell](https://blink.sh/) is a professional SSH client for iOS/iPadOS with Mosh support.

### Setup

1. **Install Blink** from the App Store

2. **Copy your SSH private key to iPad**

   **Option A: AirDrop (Recommended)**
   ```bash
   # On your Mac, open the key in Finder for AirDrop
   open -R ~/.ssh/id_devserver
   # Right-click → Share → AirDrop → Select your iPad
   # On iPad: Save to Files app
   ```

   **Option B: Copy via clipboard (if same iCloud account)**
   ```bash
   # On Mac, copy the private key content
   cat ~/.ssh/id_devserver | pbcopy
   # On iPad in Blink: Settings → Keys → + → Create New
   # Name: devserver
   # Paste the key content in the "Private Key" field
   ```

   **Option C: iCloud Drive**
   ```bash
   # Copy to iCloud Drive (temporary - delete after import!)
   cp ~/.ssh/id_devserver ~/Library/Mobile\ Documents/com~apple~CloudDocs/
   # On iPad: Files app → iCloud Drive → select the key
   # After importing to Blink, DELETE from iCloud Drive for security
   ```

3. **Import key in Blink**:
   - Settings → Keys → + (Add)
   - If using AirDrop/iCloud: "Import from File" → select the key
   - If using clipboard: "Create New" → paste content
   - Name it: `devserver`

4. **Create a host**:
   - Settings → Hosts → + (Add Host)
   - Alias: `dev` (or whatever you like)
   - Hostname: Your server IP or domain
   - User: `fx` (your username)
   - Key: Select `devserver`
   - Port: 22

5. **Connect**:
   ```
   mosh dev
   ```

> **Security Note**: After copying your key to iPad, delete any temporary copies (iCloud Drive, Downloads). The key should only exist in Blink's secure storage and on your Mac.

### Why Mosh?

Mosh (Mobile Shell) is essential for mobile development:
- **Survives disconnects**: WiFi drops, cellular handoffs, iPad sleep
- **Instant echo**: Characters appear immediately, no lag feeling
- **Roaming**: Change networks without reconnecting

```bash
# From your Mac or iPad
mosh myserver
```

---

## Cost-Free Local Alternatives

If you want to test the setup locally before committing to a cloud server, or prefer local development:

### Option 1: Docker/Podman Container

The fastest way to try the environment locally:

```bash
# Using Docker
docker run -it --name claude-dev ubuntu:24.04 bash

# Or using Podman (rootless)
podman run -it --name claude-dev ubuntu:24.04 bash

# Inside the container, run the bootstrap
curl -fsSL https://raw.githubusercontent.com/fxmartin/bootstrap-dev-server/main/bootstrap-dev-server.sh | bash
```

**Pros**: Quick, disposable, no VM overhead
**Cons**: No Mosh (container networking), ephemeral by default

To persist your work:
```bash
# Create with volume mount
docker run -it -v ~/projects:/home/fx/projects --name claude-dev ubuntu:24.04 bash
```

### Option 2: Parallels Desktop VM (macOS)

For a more production-like local environment:

1. **Download Ubuntu Server 24.04** from [ubuntu.com/download/server](https://ubuntu.com/download/server)

2. **Create VM** in Parallels:
   - 2 CPU, 2-4GB RAM, 20GB disk
   - Network: Shared (for SSH access from Mac)

3. **Install Ubuntu Server** (not Desktop—we want lean)

4. **Copy SSH key and bootstrap**:
   ```bash
   # From Mac terminal
   ssh-keygen -t ed25519 -f ~/.ssh/id_devserver  # if not exists
   ssh-copy-id -i ~/.ssh/id_devserver fx@<VM_IP>

   # SSH in and bootstrap
   ssh fx@<VM_IP>
   curl -fsSL https://raw.githubusercontent.com/fxmartin/bootstrap-dev-server/main/bootstrap-dev-server.sh | bash
   ```

**Pros**: Full VM isolation, Mosh works, matches cloud setup exactly
**Cons**: Uses local resources, not accessible from other devices

See [Appendix B: Parallels VM Setup](#appendix-b-parallels-vm-setup) for detailed steps.

---

## Post-Installation

### Herdr

[Herdr](https://herdr.dev) is an agent multiplexer: it keeps coding agents in persistent
terminal panes and shows at a glance which are running, waiting, or idle. It ships in the
default Nix profile (and the dev shell) — just run `herdr`.

On x86_64-linux the flake pins herdr to **0.9.3**, the fleet version (upstream's release binary,
fetched by hash; the remote jump and `herdr machine add` need equal versions on both ends). Other
systems, such as an aarch64-linux Parallels VM, keep whatever version nixpkgs ships, so the remote
jump and `herdr machine add` may not work with them. The bootstrap runs the
server as a systemd **user service**, `~/.config/systemd/user/herdr.service`
(`ExecStart=~/.nix-profile/bin/herdr server`, `PATH` set to the profile so every pane gets the full
toolset, `Restart=on-failure`), enables it with linger so it starts at boot, and leaves the socket at
`~/.config/herdr/herdr.sock`. The unit is rewritten only when its content drifts.

A herdr server already running outside the unit is **left running**, and the bootstrap logs the
conflict: stopping a server ends its sessions and agent panes. To hand over to the unit, re-run with
`--restart-herdr` (or `RESTART_HERDR=true`); the bootstrap warns, stops that server and starts the unit.
Run that from a shell outside herdr: inside a herdr pane the bootstrap refuses and leaves the server
running, because stopping it would end the pane and the bootstrap with it.
If the service cannot be set up, the bootstrap logs the error and carries on, so the SSH hardening
is still applied; fix the cause and re-run it.
Check the service with `systemctl --user status herdr`.
The remote-jump check and the rest of the fleet join steps are in the [fleet onboarding runbook](docs/fleet-onboarding.md).

#### Logging in: attaching to herdr

An interactive `ssh dev` attaches the herdr client, so you resume your agents straight away. Leaving herdr
returns to the plain login shell. The attach lives in the `# >>> nix-dev-env >>>` block of `~/.bashrc`, because
bash is the login shell on a provisioned server. The `# >>> nix-dev-env zsh config >>>` block of `~/.zshrc`
carries the same guard for a login shell changed to zsh. The bootstrap rewrites both when their content drifts.

| Login | Attaches? |
|-------|-----------|
| Interactive (`ssh dev`: `SSH_TTY` set, no forced command) | yes |
| `mosh dev` | yes, its default `ssh -tt` leaves `SSH_TTY` set. `mosh --no-ssh-pty` gets a plain shell |
| A shell named on the command line (`ssh -t dev bash`) | yes, add `-o SetEnv=NO_HERDR=1` for a plain one |
| `ssh dev '<cmd>'`, `ssh -t dev '<cmd>'`, scp, acmd forwards, `acm peers` probes | no, and the login adds nothing to the output |
| Already inside herdr (`HERDR_ENV` set) | no, so herdr never nests |
| Inside tmux (`TMUX` set) | no, so herdr never nests in the fallback |
| A shell opened after leaving herdr (`zsh`, `exec zsh`, `dev`) | no, the login exports `NO_HERDR=1` before it attaches |
| `NO_HERDR=1` in the environment | no |

Escape hatch: `ssh -o SetEnv=NO_HERDR=1 dev` gets a plain shell. The hardened sshd config carries
`AcceptEnv NO_HERDR` for this. A hardening file that predates it is regenerated whole from the template on the
next bootstrap run, with no backup, so check `/etc/ssh/sshd_config.d/99-hardening.conf` for hand edits first.

tmux is no longer launched on login. The bootstrap removes the marked block it used to write to
`~/.tmux.conf` and leaves any lines outside the markers untouched. The `tmux` package stays in the
profile for one more cycle.

### acmd (agentic-coding-monitor)

`acmd` is the daemon the XPS overlay reads for this server's agents, sdlc runs and vitals. `acmd` and
the `acm` CLI come from the `agentic-coding-monitor` flake input (`packages.<system>.acm`), pinned by
`flake.lock` and part of the `dev-env` profile, so `acm peers` on the XPS shows this server with
install `nix` and `acm peers deploy dev-server` refuses it ("managed by nix: bump the acm pin").
**Upgrading acm is a merge request here**: `nix flake lock --update-input agentic-coding-monitor`,
commit `flake.lock`, merge. A bootstrap re-run upgrades the profile and restarts `acmd` when its
binary changed (the weekly update upgrades the profile too, but a running `acmd` keeps its old
binary until the next bootstrap run).

The bootstrap runs it as a systemd **user service**, `~/.config/systemd/user/acmd.service`, the unit
of acm's `homeManagerModules.acmd` (`ExecStart=~/.nix-profile/bin/acmd`, `Restart=on-failure`,
`WantedBy=default.target`) with `PATH` set to the profile and `~/.local/bin`, so acmd finds `sdlc` and
herdr's socket. It also sets `ACM_HOST_LOCATION=Hetzner · Helsinki`, the label the fleet overlay
shows under this server's name. The unit is rewritten only when its content drifts, followed by `daemon-reload` and
`enable --now`. The state directory `~/.local/state/acm` is created with mode `0700`. A previous push
install (`acm peers deploy`, `make install`: `~/.local/bin/acmd`, `acm` and their `.prev`/`.new`
copies) is removed, and its unit replaced, so only the Nix-managed daemon runs. That happens only
once the profile holds `acmd`: until then the push install keeps running untouched. acmd needs
linger to outlive your SSH session and start at boot, so the step enables it, as herdr's does.

The input is private (the GitHub mirror `fxmartin/agentic-coding-monitor` of the GitLab project), so
nix fetches it with a **read-only token** in your `~/.config/nix/nix.conf`:

```
access-tokens = github.com=<read-only token>
```

Supply it once at bootstrap time and the script stores it there with mode `0600`, replacing only the
`github.com` entry:

```bash
ACM_NIX_ACCESS_TOKEN=<token> ./bootstrap-dev-server.sh
```

The token is never logged and never written anywhere else, the repo clone included. Without it the
bootstrap logs an error naming `access-tokens` in `nix.conf`, cannot fetch or upgrade the `dev-env`
profile (it carries acm), skips the acmd service and the Nix cache warm-up, but carries on with the
rest, so the SSH hardening is still applied; add the token and re-run. A service that cannot be set
up is logged the same way. Check it with `systemctl --user status acmd`.
The `[[peers]]` entry to add on the XPS aggregator, and the checks that follow, are in the [fleet onboarding runbook](docs/fleet-onboarding.md).
The peer entry needs `socket = "/run/user/<uid>/acm.sock"` (acmd listens on `$XDG_RUNTIME_DIR/acm.sock` on Linux; on a Mac it is the absolute `~/.local/state/acm/acm.sock`). Peers reach it with `ssh -L`, which `AllowTcpForwarding no` also blocks, so the SSH hardening drop-in allows local forwards for the dev user only (`Match User`, remote forwarding stays off). That lands only when the hardening phase runs: do not pass `--skip-security-hardening` on the re-run.

Everything that builds the default toolset needs the same token: `dev`, `dev-update` and
the weekly timer all fail without the token, so a server that lacks it keeps its previous profile and
its Sunday run reports `failed` until the token is in `nix.conf`. `dev minimal` and `dev python` do
not use acm.

`hcloud-provision.sh` does not forward the token, because that would put it on the remote command
line, so its default run takes the missing-token path. Either add the token and re-run the bootstrap
afterwards, or skip the provisioner's bootstrap and pass the token yourself:

```bash
./hcloud-provision.sh --no-bootstrap
ssh dev-server
curl -fsSL https://raw.githubusercontent.com/fxmartin/bootstrap-dev-server/main/bootstrap-dev-server.sh | ACM_NIX_ACCESS_TOKEN=<token> bash
```

### sdlc and GitLab

`sdlc fix` and `sdlc build` run on the server against the local-ci-cd GitLab at `http://gitlab.test`
(`GITLAB_HOST=gitlab.test`). That needs Tailscale split DNS (`--accept-dns`, above) and a tailnet ACL that
lets `tag:trusted` reach the GitLab host on port 80. `tests/verify-server.sh` checks both and names the fix.
The `glab auth login` step and an end-to-end `sdlc fix` smoke test are in the [fleet onboarding runbook](docs/fleet-onboarding.md).

The bootstrap also sets `XDG_STATE_HOME=$HOME/.local/state` (`~/.config/environment.d/10-xdg-state.conf` for systemd user units, a `~/.profile` block for logins) so `sdlc` and `acmd` share `~/.local/state/sdlc/registry.json`; a legacy `~/.sdlc/registry.json` is moved there. herdr picks the variable up at its next restart, which the bootstrap never forces.

To upgrade the controller, change `SDLC_CONTROLLER_TAG` in `config/versions.env`, merge, wait for the
GitHub mirror to sync (up to five minutes), and re-run the bootstrap on the server, which pulls first.
The installer alone does not pull: it reads the clone's `config/versions.env`, so on a stale clone it
reports "already installed" and changes nothing. To run it directly, pull first:

```bash
git -C ~/.local/share/bootstrap-dev-server pull
bash ~/.local/share/bootstrap-dev-server/scripts/install-sdlc-controller.sh
```

The installer skips the upgrade (warning with the PIDs, exit 0) while an `sdlc build|fix|resume|queue run`
of your user is running, since replacing the venv crashes it. Re-run the bootstrap when it finishes, or set
`SDLC_FORCE_REINSTALL=1` to override and accept that those runs will crash.

**Concurrency**: on this server size (cx33: 4 vCPU / 8 GB) run 1-2 concurrent workers, or pass
`--sequential`. Each worker runs a Claude Code session *and* the repo's test suite at the same time, so
three or more workers exhaust the memory (the bootstrap configures no swap, so the kernel starts
OOM-killing them) and make timing-sensitive tests flake.

### GitHub Authentication

MCP servers were removed from this flake — Context7 and Sequential Thinking pulled in a
`mcp-servers-nix` input that pinned Node.js to v22 and blocked nixpkgs upgrades. The
bootstrap (`scripts/setup-dev-env.sh`) now prunes any leftover entries from `~/.claude.json`, since their
`/nix/store` paths are garbage-collected and Claude Code would fail to start them.

GitHub operations use the `gh` CLI (included in the dev shell). Authenticate with:

```bash
gh auth login
```

### Project-Specific Environments

Create a `flake.nix` in any project for custom dependencies:

```nix
{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      devShells.${system}.default = pkgs.mkShell {
        buildInputs = with pkgs; [
          postgresql
          redis
        ];
      };
    };
}
```

Then:
```bash
cd your-project
nix develop
```

---

## Monitoring (node_exporter)

The server exposes Prometheus metrics with [node_exporter](https://github.com/prometheus/node_exporter),
scraped by the Prometheus instance on the TerraMaster NAS over Tailscale
([fxmartin/nix-install](https://github.com/fxmartin/nix-install) Epic-15 "Fleet Cockpit",
issues #571-#575). Nothing else is installed here: no Prometheus, no Grafana, no alerting.

**node_exporter has no authentication.** On a public Hetzner box the whole security model is:

1. **Tailnet-only bind.** The unit starts through `config/node-exporter-start.sh`, which resolves
   the node's Tailscale IPv4 (`tailscale ip -4`) and binds `--web.listen-address=<ip>:9100`.
   It never binds `0.0.0.0`: if the tailnet is not up it retries 12 x 10 s, then exits non-zero,
   and the unit's `StartLimit` stops a permanently-down tailnet from crash-looping forever.
2. **Firewall on `tailscale0` only.** `ufw allow in on tailscale0 to any port 9100 proto tcp`.
   There is no rule on the public interface.
3. **Tailscale ACL.** Only the metrics collector may reach `dev-server:9100`. The grant
   lives in the tailnet policy; see nix-install `docs/apps/security/tailscale-acl.md`.

Install details (`scripts/install-node-exporter.sh`, run by bootstrap phase 5, safe to re-run):

- Pinned release, downloaded from the versioned release path (never `/releases/latest`) and
  verified against the release's `sha256sums.txt` before extraction.
- Binary at `/usr/local/bin/node_exporter`, run by the dedicated `node_exporter` system user
  (nologin) from the system unit `/etc/systemd/system/node-exporter.service`.
- Collectors: defaults plus `--collector.systemd` (unit state) and
  `--collector.textfile.directory=/var/lib/node_exporter/textfile`, an empty directory reserved
  for future custom metrics.

Check it with `tests/verify-server.sh` (unit active, `/metrics` served on the Tailscale IP,
nothing bound on `0.0.0.0:9100`), or by hand from a tailnet machine:

```bash
curl -s http://$(ssh dev-server tailscale ip -4):9100/metrics | grep node_exporter_build_info
```

## acm Fleet Aggregator (Android app)

The dev server is always on, so its acmd is the aggregator acm's Android app reads over Tailscale
(agentic-coding-monitor Epic-17). `scripts/setup-acm-fleet.sh` and `scripts/install-ntfy.sh` set the
server side up; the bootstrap runs both, and both are safe to re-run on their own. The steps that
happen elsewhere are in the [runbook](docs/fleet-onboarding.md#6-android-app-fleet-aggregator).

**Peers.** `config/acm-peers.toml` lists the XPS, the M3 Max, home-lab, and the monitor-only agent-memory and
nas-luxembourg. They are written to a
marker block in `~/.config/acm/config.toml`, and acmd restarts when the block changes. Peers you add
outside the block stay, and win over a repository entry with the same label. A `ssh` value may be
`user@host`: without a user, the login is this server's user. A peer whose sshd is not on port 22 takes `port = <n>`
(the NAS: 2222); the script writes it to `~/.ssh/config`, never to `config.toml`, because acm has no such key.

**Peer key.** `~/.ssh/id_acm_peers` (ed25519, no passphrase, because acmd uses it unattended) is
generated once, and printed on every run as the restricted line each peer must authorise (nix-install for the Macs, the XPS's `authorized_keys`, home-lab):

```
restrict,port-forwarding,command="/usr/bin/false" ssh-ed25519 AAAA… acm-peers@dev-server
```

acmd only runs `ssh -N -L`, which requests no session, so the forced command never runs and a copy of the key gives no shell. This needs an absolute `socket` for every peer (the Macs: `/Users/<user>/.local/state/acm/acm.sock`), so acmd runs no remote command; a peer without one is refused. A marker
block in `~/.ssh/config` selects it for the peers and accepts each peer's host key on first contact.

**Phones.** Each line of `config/acm-phone-keys.pub`, or of `~/.config/acm/phone-keys.pub` if you would
rather keep it out of the repository (`ACM_PHONE_KEYS_FILE` overrides both), must be exactly what
`acm mobile key-line` prints. Pass `--acm` so the forced command is the profile path:

```bash
acm mobile key-line --acm "$HOME/.nix-profile/bin/acm" --level p3 --name pixel-10-pro <pubkey-file>
```

The lines go into a marker block in `~/.ssh/authorized_keys`; your other keys are left alone. A line
in any other form is refused and fails the run, while the valid ones still apply. So is a `/nix/store`
acm path, which garbage collection would delete, and a name other than letters, digits, `-` and `_`.

**Revoking a phone.** The scripts read the server's clone and neither one updates it, and `dev-update`
does not run them. So the order matters: remove the line by merge request, then on the server:

```bash
dev-update
bash ~/.local/share/bootstrap-dev-server/scripts/setup-acm-fleet.sh
bash ~/.local/share/bootstrap-dev-server/scripts/install-ntfy.sh
```

Do not edit the file in the clone: `dev-update` and the weekly timer reset it to `origin/main`, and the
next run enrols the phone again.

If a lost phone cannot wait for a merge, use the override, which only applies once it exists. This
creates it from the current lines and leaves an existing one alone:

```bash
[[ -e ~/.config/acm/phone-keys.pub ]] || cp ~/.local/share/bootstrap-dev-server/config/acm-phone-keys.pub ~/.config/acm/phone-keys.pub
```

Remove the phone's line from `~/.config/acm/phone-keys.pub` and run both scripts (no `dev-update`
needed). While that file exists the repository file is ignored, so keep making changes there, or merge
the removal, delete the file and run both scripts again.

**ntfy** carries acm's alerts to the phones through UnifiedPush. Like node_exporter it is pinned
(`NTFY_VERSION` in `config/versions.env`), sha256-verified, run by a dedicated `ntfy` user, bound to the
Tailscale IP only by `config/ntfy-start.sh`, and open on `tailscale0` only. Access is denied by default.
Each phone gets a user named after it, the topic `acm-<name>` and read access to `up*`; a revoked phone's
user goes at the restart. Its password is in `~/.config/acm/ntfy/<name>.password` (mode 0600), for the
ntfy app. `up*` topics are anonymous write-only, which UnifiedPush requires: acmd publishes without
credentials, so any tailnet node that knows a phone's random topic name can post to it.

Like node_exporter, ntfy gives up about six minutes after boot if the tailnet is not up. After the
first `tailscale up`, run `sudo systemctl restart ntfy`.

## Updating Packages (`flake.lock`)

The repository is the only source of `flake.lock`. The server never runs `nix flake update`: the weekly `nix-flake-update.timer` and the `dev-update` shell function both apply exactly what is on `main`:

1. `git fetch` + `git reset --hard origin/main` on `~/.local/share/bootstrap-dev-server`, then `git submodule update --recursive`
2. `nix build ~/.config/nix-dev-env#dev-env --no-update-lock-file`
3. Only if the build succeeds, `nix profile upgrade dev-env`
4. After the upgrade, `scripts/install-sdlc-controller.sh` converges the sdlc controller to the tag pinned in `config/versions.env` (same tag = no-op; refuses while an sdlc run is active). A missing, failing or refusing installer prints a warning naming `bash ~/.local/share/bootstrap-dev-server/scripts/install-sdlc-controller.sh` to re-run and does not fail the update

A failed fetch or build leaves the previous profile in place; the weekly service reports `failed` in its email. Because the reset is hard, local edits to tracked files in the checkout are discarded - the service and `dev-update` log the file list and short stat (and any local commits) before they go, so nothing vanishes silently. Put changes in a merge request instead.

`--no-update-lock-file` means the box never locks anything itself: if a merged `flake.nix` needs a lock change nobody committed, the run fails instead of writing an unreviewed `flake.lock`. The bootstrap's profile step refuses the same way.

`dev-update` lives in generated blocks in `~/.bashrc` and `~/.zshrc`. Re-running the bootstrap rewrites those blocks when their content drifts, keeps everything outside the markers, and saves the previous file as `.backup`. A box provisioned earlier keeps its old `dev-update`, which still runs `nix flake update`, until that re-run; open a new shell afterwards.

**To get newer packages** (maintainer, on a dev machine):

```bash
git checkout -b chore/update-lock
just update-lock          # nix flake update, then nix flake check
git commit -am "chore: update flake.lock"
```

`just update-lock` also moves the `agentic-coding-monitor` pin, so the machine running it needs the read token in its own `nix.conf` (see [acmd](#acmd-agentic-coding-monitor)).

Open a merge request with the new `flake.lock`. Once it is merged, the next Sunday run (or `dev-update`) picks it up, and reverting the merge reverts the packages.

---

## SSH Key Security

This project uses a **dedicated SSH key** (`~/.ssh/id_devserver`) for dev server access, separate from your GitHub or other service keys.

### Why a Dedicated Key?

| Benefit | Description |
|---------|-------------|
| **Isolation** | Compromised key doesn't affect GitHub, GitLab, etc. |
| **Auditability** | Easy to identify dev server access |
| **Rotation** | Rotate without affecting other services |

### Adding a Passphrase (Recommended)

The provisioning script creates the key without a passphrase for automation. Add one after:

```bash
# Use the helper script
./scripts/secure-ssh-key.sh

# Or manually
ssh-keygen -p -f ~/.ssh/id_devserver

# Add to ssh-agent with Keychain (macOS)
ssh-add --apple-use-keychain ~/.ssh/id_devserver
```

### SSH Config Security

The provisioning script creates secure SSH config entries:

```
Host myserver
    HostName 1.2.3.4
    User fx
    IdentityFile ~/.ssh/id_devserver
    IdentitiesOnly yes         # Only use specified key
    AddKeysToAgent yes         # Auto-add to ssh-agent
    UseKeychain yes            # Store passphrase in Keychain
    ForwardAgent no            # Don't forward agent (security)
```

---

## Security Notes

### SSH Configuration

After bootstrap, SSH is hardened:
- **Key-only authentication** (passwords disabled)
- **Root login disabled**
- **Strong ciphers**: chacha20-poly1305, aes256-gcm
- **Max 3 auth attempts**
- **30-second login grace period**

### Firewall Rules

**UFW** allows only:
- SSH (configurable port, default 22) with rate limiting
- Mosh (UDP 60000-60010)

**Rate limiting**: Blocks IP addresses after 6 connection attempts within 30 seconds. This protects against brute-force attacks while allowing legitimate reconnections.

**GeoIP blocking** (optional): When enabled, only allows connections from whitelisted countries. Uses nftables backend with daily IP database updates. Tailscale provides bypass access if you get locked out.

geoip-shell filters the **public interface only** (the default-route NIC, override with `GEOIP_IFACES`), never `-i all`: its whitelist ends in a drop and tailnet sources (100.64.0.0/10) belong to no country, so covering `tailscale0` drops every inbound tailnet connection (SSH, ntfy on 2586). Re-running the bootstrap reconfigures an existing install the same way. `tests/verify-server.sh` fails if geoip-shell covers `tailscale0`/all interfaces, or if Tailscale SSH is on (`tailscale debug prefs` shows `"RunSSH": true`; never pass `--ssh` - it hides a broken port 22 by answering inside tailscaled).

### Fail2Ban

- **3 failed attempts** → 24-hour ban
- Monitors `/var/log/auth.log`

### Daily Security Report

During bootstrap, you'll be prompted to configure SMTP settings for daily security emails. The report includes:

| Section | Metrics |
|---------|---------|
| **Fail2Ban** | Banned IPs (24h), currently banned, IP list |
| **SSH** | Failed attempts, invalid users, accepted logins |
| **UFW** | Blocked connections count |
| **Audit** | PAM failures, sudo usage, config changes |
| **System** | Uptime, load average, disk usage |

**Test commands:**
```bash
# Preview report without sending
sudo /usr/local/bin/security-report.sh --stdout

# Send test email
sudo /usr/local/bin/security-report.sh --test

# Send full report now
sudo /usr/local/bin/security-report.sh

# Check msmtp log
sudo cat /var/log/msmtp.log

# Verify cron job
sudo crontab -l | grep security
```

The report is sent daily at **7am Europe/Paris** via msmtp (installed from Nix flake).

---

## Troubleshooting

### Bootstrap disconnected mid-way

This is normal during Phase 3 (Security Hardening). See [SSH Disconnection During Bootstrap](#ssh-disconnection-during-bootstrap) for recovery steps. The script is idempotent - just reconnect and re-run it.

### Can't SSH after running script

SSH key must be copied **before** bootstrap (it disables password auth):
```bash
ssh-copy-id -i ~/.ssh/id_devserver user@server-ip
```

If locked out: Use Hetzner rescue mode or VM console.

### Claude Code authentication

First run requires OAuth:
```bash
dev
claude  # Provides URL for headless auth
```

### Nix command not found

Source the profile or reconnect:
```bash
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
```

### Nix store filling up the disk

The weekly update (`nix-flake-update.timer`) builds a new closure whenever `main`'s `flake.lock` changed, so old generations and unreferenced store paths must be reclaimed or the disk fills up. Bootstrap installs a weekly `nix-gc.timer` (Sundays at 4am) that runs `nix-collect-garbage --delete-older-than 30d` to handle this automatically.

Check it's enabled:
```bash
systemctl status nix-gc.timer
```

On a server bootstrapped before this timer existed, or if disk usage is already critical, reclaim space manually:
```bash
nix-collect-garbage --delete-older-than 30d
# or, more aggressively:
sudo nix-collect-garbage -d
```

### Slow first `nix develop`

First run downloads packages. Subsequent runs are instant. Pre-warm with:
```bash
cd ~/.config/nix-dev-env
nix build .#devShells.x86_64-linux.default --no-link
```

### New packages not available after updating flake.nix

The dev shell is loaded once when you enter it. After updating `flake.nix`:
```bash
exit    # Exit current dev shell
dev     # Re-enter to load new packages
```

Since `~/.config/nix-dev-env` is a symlink to the repo, changes to `flake.nix` are picked up immediately - you just need a fresh shell session.

### Locked out by GeoIP blocking

If you're traveling and can't connect from a whitelisted country:

1. **Use Tailscale** (recommended): Connect via Tailscale IP which bypasses GeoIP
   ```bash
   ssh fx@100.x.x.x  # Your server's Tailscale IP
   ```

2. **Hetzner Console**: Use VNC access via the Hetzner Cloud web console

3. **Temporarily disable GeoIP** (from console or Tailscale):
   ```bash
   sudo geoip-shell off
   ```

4. **Add a country temporarily**:
   ```bash
   sudo geoip-shell configure -z -m whitelist -c "LU FR GR US" -i "$(ip -o route show default | awk '{print $5; exit}')" -l none
   ```

5. **Check GeoIP status**:
   ```bash
   sudo geoip-shell status
   ```

### SSH connection refused on custom port

If using a non-standard SSH port and can't connect:

1. Verify the port is open in UFW:
   ```bash
   sudo ufw status | grep <port>
   ```

2. Check SSH is listening on the correct port:
   ```bash
   sudo ss -tlnp | grep sshd
   ```

3. Verify ssh.socket is disabled (Ubuntu 24.04):
   ```bash
   sudo systemctl status ssh.socket  # Should be inactive
   ```

---

## Configuration Options

Environment variables for the bootstrap script:

| Variable | Default | Description |
|----------|---------|-------------|
| `DEV_USER` | Current user | Username for setup |
| `SSH_PORT` | 22 | SSH port (use non-standard like 22222 for security) |
| `MOSH_PORT_START` | 60000 | Mosh UDP range start |
| `MOSH_PORT_END` | 60010 | Mosh UDP range end |
| `REGEN_HOST_KEYS` | false | Regenerate SSH host keys |
| `UFW_RATE_LIMIT` | true | Enable UFW rate limiting for SSH |
| `GEOIP_ENABLED` | true | Enable GeoIP country-based blocking |
| `GEOIP_COUNTRIES` | LU,FR,GR | Comma-separated whitelist of country codes |
| `GEOIP_IFACES` | default-route NIC | Interfaces geoip-shell filters. `all` and `tailscale0` are refused |
| `ACM_NIX_ACCESS_TOKEN` | (unset) | Read-only GitHub token for the private acm flake input; stored in `~/.config/nix/nix.conf` `access-tokens` (mode 0600), never logged |
| `ACM_PEERS_FILE` | `config/acm-peers.toml` | Peers for the [acm fleet aggregator](#acm-fleet-aggregator-android-app) |
| `ACM_PHONE_KEYS_FILE` | `~/.config/acm/phone-keys.pub` if present, else `config/acm-phone-keys.pub` | Phone `authorized_keys` lines, as printed by `acm mobile key-line` (public keys only) |

### GeoIP Country Codes

Common country codes for the whitelist:
- **EU**: DE (Germany), FR (France), NL (Netherlands), BE (Belgium), LU (Luxembourg), AT (Austria), CH (Switzerland)
- **Nordic**: FI (Finland), SE (Sweden), NO (Norway), DK (Denmark)
- **Southern EU**: ES (Spain), IT (Italy), PT (Portugal), GR (Greece)
- **UK/Ireland**: GB (United Kingdom), IE (Ireland)
- **Americas**: US (United States), CA (Canada)
- **Asia-Pacific**: JP (Japan), AU (Australia), SG (Singapore)

Example for European access only:
```bash
GEOIP_COUNTRIES="DE,FR,NL,BE,LU,AT,CH,GB,IE" ./bootstrap-dev-server.sh
```

### Logging Configuration

All scripts use a unified logging library with timestamps, log levels, and optional file output.

| Variable | Default | Description |
|----------|---------|-------------|
| `LOG_LEVEL` | INFO | Minimum level: DEBUG, INFO, WARN, ERROR |
| `LOG_FILE` | (auto) | Path to log file |
| `LOG_DIR` | `~/.local/log/bootstrap` | Directory for auto-created logs |
| `LOG_TIMESTAMPS` | true | Include timestamps in output |
| `NO_COLOR` | (unset) | Disable colored output |

**View logs:**
```bash
# List recent logs
ls -la ~/.local/log/bootstrap/

# Follow latest bootstrap log
tail -f ~/.local/log/bootstrap/bootstrap-dev-server-*.log

# View provisioning log
tail -f ~/.local/log/bootstrap/hcloud-provision-*.log
```

---

## File Structure

After installation:

```
~
├── .claude.json               # Claude Code config
├── .claude/
│   ├── agents/                # Custom agent definitions (symlinked)
│   └── commands/              # Custom slash commands (symlinked)
├── .config/
│   └── nix-dev-env -> ~/.local/share/bootstrap-dev-server  # Symlink!
├── .local/
│   ├── log/bootstrap/         # Log files from bootstrap and provisioning
│   │   ├── bootstrap-dev-server-YYYYMMDD-HHMMSS.log
│   │   └── hcloud-provision-YYYYMMDD-HHMMSS.log
│   └── share/bootstrap-dev-server/  # Clone of this repo
│       ├── flake.nix          # Dev environment definition
│       ├── flake.lock         # Locked package versions (updated via `just update-lock` + MR)
│       ├── justfile           # Maintainer recipes (update-lock)
│       ├── external/
│       │   └── nix-install/   # Git submodule (Claude configs source)
│       │       └── config/claude/
│       ├── lib/
│       │   ├── logging.sh     # Shared logging library
│       │   ├── rc-block.sh    # Keeps generated rc blocks current
│       │   └── acm-phone-keys.sh  # Phone key file and line validation
│       ├── config/
│       │   ├── node-exporter.service   # node_exporter system unit
│       │   ├── node-exporter-start.sh  # ExecStart wrapper: Tailscale-IP bind
│       │   ├── ntfy.service            # ntfy system unit
│       │   ├── ntfy-start.sh           # ExecStart wrapper: Tailscale-IP bind
│       │   ├── ntfy-server.yml         # ntfy settings
│       │   ├── acm-peers.toml          # Machines this server aggregates
│       │   └── acm-phone-keys.pub      # Phones allowed to run acm bridge
│       ├── profiles/
│       │   └── nyx.sh         # Nyx profile installation script
│       ├── scripts/
│       │   ├── secure-ssh-key.sh  # Add passphrase to SSH key
│       │   ├── install-node-exporter.sh  # node_exporter installer
│       │   ├── install-ntfy.sh    # ntfy installer
│       │   └── setup-acm-fleet.sh # acm peers, peer key, phone keys
│       └── tests/
│           ├── *.bats         # Unit test suites (300 tests)
│           ├── e2e/
│           │   ├── Dockerfile.ubuntu24  # E2E test container
│           │   └── e2e-runner.sh        # E2E test orchestrator
│           └── verify-server.sh   # Post-install verification
├── .bashrc                    # Shell integration
├── CLAUDE.md                  # Claude Code instructions
└── projects/                  # Your projects
```

**Note**: `~/.config/nix-dev-env` is a symlink to the repo. Changes to `flake.nix` are reflected immediately (after re-entering the dev shell with `dev`).

### Claude Code Configuration

Claude Code agents, commands, and global CLAUDE.md are sourced from the [`nix-install`](https://github.com/fxmartin/nix-install) repository via Git submodule. This ensures consistent Claude Code configuration across all environments.

The `~/.claude/` directory contains symlinks to the submodule:
- `agents/` → Custom agent definitions
- `commands/` → Slash command definitions
- `CLAUDE.md` → Global instructions

**Updating Claude configs:**
```bash
dev-update   # Resets to origin/main + syncs submodule automatically
```

---

## Appendix A: Manual Hetzner Setup

If you prefer manual control over automated provisioning:

### Step 1: Create SSH Key

```bash
ssh-keygen -t ed25519 -C "devserver-$(date +%Y%m%d)" -f ~/.ssh/id_devserver
cat ~/.ssh/id_devserver.pub | pbcopy  # Copy to clipboard
```

### Step 2: Add Key to Hetzner

1. Log into [Hetzner Cloud Console](https://console.hetzner.cloud/)
2. Go to **Security** → **SSH Keys** → **Add SSH Key**
3. Paste your public key

### Step 3: Create Server

1. **Servers** → **Add Server**
2. **Location**: Choose nearest (fsn1 for EU, ash for US East)
3. **Image**: Ubuntu 24.04
4. **Type**: CX33 (recommended) or CX23 for budget
5. **SSH Key**: Select yours
6. **Name**: `dev-server`
7. **Create & Buy now**

### Step 4: Connect and Bootstrap

```bash
# Connect as root initially
ssh -i ~/.ssh/id_devserver root@YOUR_SERVER_IP

# Create your user
adduser fx
usermod -aG sudo fx
mkdir -p /home/fx/.ssh
cp ~/.ssh/authorized_keys /home/fx/.ssh/
chown -R fx:fx /home/fx/.ssh
chmod 700 /home/fx/.ssh
chmod 600 /home/fx/.ssh/authorized_keys

# Switch to user and bootstrap
su - fx
curl -fsSL https://raw.githubusercontent.com/fxmartin/bootstrap-dev-server/main/bootstrap-dev-server.sh | bash
```

### Step 5: Reconnect

```bash
# Disconnect and reconnect as your user (not root!)
ssh -i ~/.ssh/id_devserver fx@YOUR_SERVER_IP

# Or add to SSH config for convenience
cat >> ~/.ssh/config << EOF

Host dev-server
    HostName YOUR_SERVER_IP
    User fx
    IdentityFile ~/.ssh/id_devserver
    IdentitiesOnly yes
    ForwardAgent no
EOF

ssh dev-server
```

### Hetzner Tips

- **Snapshots**: Create before major changes (€0.01/GB/month)
- **Backups**: Enable automatic backups (20% of server price)
- **Firewall**: Hetzner has its own firewall (Security → Firewalls)
- **Rescue Mode**: If locked out, enable rescue mode to fix issues

---

## Appendix B: Parallels VM Setup

Detailed instructions for setting up a local VM with Parallels Desktop on macOS.

### Prerequisites

- macOS 11+ (Big Sur or later)
- Parallels Desktop 18+
- 20GB+ free disk space

### Step 1: Download Ubuntu Server

1. Go to [ubuntu.com/download/server](https://ubuntu.com/download/server)
2. Download **Ubuntu Server 24.04 LTS** (~2.5GB)

### Step 2: Create VM

1. **File → New** in Parallels
2. **Install from image** → Select the ISO
3. Name: `dev-server`
4. **Customize before installation**:
   - CPU: 2 cores
   - Memory: 2048-4096 MB
   - Disk: 20 GB
   - Network: Shared

### Step 3: Install Ubuntu

1. Language, keyboard, network (DHCP)
2. **Use entire disk** (no LVM for simplicity)
3. Username: `fx`, strong password
4. **Install OpenSSH server** ✓
5. Skip snaps
6. Reboot

### Step 4: Get VM IP

```bash
# In VM console
ip addr show | grep "inet " | grep -v 127.0.0.1
# Note the 10.211.55.X address
```

### Step 5: Copy Key and Bootstrap

```bash
# From Mac terminal
ssh-keygen -t ed25519 -f ~/.ssh/id_devserver  # if not exists
ssh-copy-id -i ~/.ssh/id_devserver fx@10.211.55.X

# SSH in
ssh -i ~/.ssh/id_devserver fx@10.211.55.X

# Bootstrap
curl -fsSL https://raw.githubusercontent.com/fxmartin/bootstrap-dev-server/main/bootstrap-dev-server.sh | bash
```

### Step 6: Verify

```bash
ssh fx@10.211.55.X
dev
claude --version
```

---

## Testing

Comprehensive test coverage ensures the bootstrap system works reliably across platforms.

### Unit Tests

**Test Coverage: 300 tests (100% passing)**

| Test Suite | Tests | Coverage |
|------------|-------|----------|
| `hcloud-provision.bats` | 78 | Provisioning logic, profile system, cross-platform compatibility |
| `bootstrap.bats` | ~100 | Bootstrap script functions |
| `logging.bats` | ~50 | Logging library |
| `flake.bats` | ~30 | Nix flake structure |
| `health-check.bats` | ~20 | System health checks |
| `secure-ssh-key.bats` | ~20 | SSH key security |

**Run Tests:**
```bash
# Install dependencies
brew install bash bats-core  # macOS (need bash 4+)
# or: sudo apt install bats  # Ubuntu

# Run all tests
/opt/homebrew/bin/bash -c "bats tests/*.bats"

# Run specific suite
bats tests/hcloud-provision.bats
bats tests/bootstrap.bats

# Run profile-specific tests
bats tests/hcloud-provision.bats -f "profile"
```

### E2E Tests

**Container-Based Integration Testing**

E2E tests validate the full bootstrap process in isolated Ubuntu 24.04 containers:

```bash
# Prerequisites: Docker or Podman installed

# Test dev profile
./tests/e2e/e2e-runner.sh --profile dev

# Test nyx profile
./tests/e2e/e2e-runner.sh --profile nyx

# Test all profiles
./tests/e2e/e2e-runner.sh --profile all

# Keep container for debugging
./tests/e2e/e2e-runner.sh --profile dev --keep-containers
```

Export `ACM_NIX_ACCESS_TOKEN` first for the run to install the `dev-env` profile; without it the bootstrap takes the [missing-token path](#acmd-agentic-coding-monitor).

**What E2E Tests Validate:**
- ✅ Phase 1: Preflight and base packages
- ✅ Phase 2: Git and GitHub CLI setup
- ✅ Phase 4: Nix installation and configuration
- ✅ Profile-specific installations (nyx, full)

**Known Limitations:**
- Security hardening skipped (requires kernel capabilities)
- GitHub authentication skipped (requires interactive browser)
- Systemd services may not work (containers lack systemd as PID 1)

These limitations are documented and expected - E2E tests focus on the installation logic rather than full system integration.

### Live VPS Validation

**Production Test Results (2026-01-26)**

Full end-to-end validation on live Hetzner Cloud VPS completed successfully for both profiles:

#### Dev Profile Test

**Configuration:**
- **Server**: Hetzner cx23 (2 vCPU, 4GB RAM, 40GB SSD)
- **Location**: nbg1 (Nuremberg, Germany)
- **Profile**: dev (base environment)
- **OS**: Ubuntu 24.04.3 LTS

**Results:**
- ✅ Complete bootstrap in **7m 26s**
- ✅ All 5 phases completed successfully
- ✅ Claude Code 2.1.19 installed and operational
- ✅ MCP servers connected (Context7, Sequential Thinking)
- ✅ Python 3.13.11, Node.js v22.22.0
- ✅ Nix environment build successful (no OOM issues)
- ✅ Security hardening applied (SSH, UFW, Fail2Ban, GeoIP, Tailscale, auditd)
- ✅ Email notifications configured

#### Nyx Profile Test

**Configuration:**
- **Server**: Hetzner cx33 (4 vCPU, 8GB RAM, 160GB SSD)
- **Location**: nbg1 (Nuremberg, Germany)
- **Profile**: nyx (dev + Clawdbot AI assistant)
- **OS**: Ubuntu 24.04.3 LTS

**Results:**
- ✅ Complete bootstrap in **~8-10m** (estimated)
- ✅ All 5 phases completed successfully
- ✅ Dev profile components installed (Claude Code, MCP servers, Nix)
- ✅ Clawdbot 2026.1.24-3 installed via npm
- ✅ Clawdbot gateway operational at `~/.local/share/npm-global/bin/clawdbot`
- ✅ No OOM issues during npm install (8GB RAM sufficient)
- ✅ Security hardening applied

#### Verified Server Requirements

| Profile | Min RAM | Recommended Server | Monthly Cost* | Status |
|---------|---------|-------------------|---------------|--------|
| dev | 4GB | cx23 | ~€5.50 | ✅ Tested |
| nyx | 8GB | cx33 | ~€11 | ✅ Tested |
| full | 8GB | cx33 | ~€11 | ⚠️ Not tested yet |

*Approximate Hetzner Cloud pricing as of 2026-01-26

#### Known Issues Resolved

1. **Email config read permission** - Required sudo for root-owned `/etc/security-report.conf` (fixed in commit `9d66a56`)
2. **Clawdbot OOM on cx23** - Removed from base flake.nix, now installed only via nyx profile (fixed in commit `9d66a56`)
3. **Hardcoded "CX11" references** - Removed server type assumptions (fixed in commit `a44fb93`)
4. **Profile-agnostic messages** - Bootstrap now displays profile-specific titles (fixed in commit `e8c7abd`)

### Cross-Platform Support

The provisioning system now works seamlessly on both macOS and Linux:

- **Platform detection**: Automatically detects OS and adjusts behavior
- **Cross-platform sed**: `sed_inplace()` wrapper handles BSD vs GNU differences
- **No orphaned files**: Automatic cleanup of temporary `.bak` files
- **Unified behavior**: Same commands work identically on macOS and Linux

**Tested Platforms:**
- ✅ macOS 13+ (Ventura, Sonoma, Sequoia) - Apple Silicon and Intel
- ✅ Linux (Ubuntu, Debian, etc.) - x86_64

---

## Advanced Bootstrap Options

For testing and special use cases, the bootstrap script supports additional flags:

```bash
# Skip GitHub CLI authentication (for CI/CD, headless environments)
./bootstrap-dev-server.sh --skip-github-auth

# Skip security hardening (for unprivileged containers)
./bootstrap-dev-server.sh --skip-security-hardening

# Stop a herdr server running outside the systemd unit (ends its sessions), so the unit takes over.
# Run it from a shell outside herdr; inside a herdr pane it refuses.
./bootstrap-dev-server.sh --restart-herdr

# Show help with all options
./bootstrap-dev-server.sh --help
```

These flags are primarily used by the E2E test infrastructure but can be useful for custom deployment scenarios.

---

## License

MIT License. See [LICENSE](LICENSE) for details.

---

## Acknowledgments

- [Determinate Systems](https://determinate.systems/) for the Nix installer
- [sadjow/claude-code-nix](https://github.com/sadjow/claude-code-nix) for Claude Code packaging
- [herdrdev/herdr](https://github.com/herdrdev/herdr) for the agent multiplexer
- [Anthropic](https://anthropic.com) for Claude Code
- [Hetzner Cloud](https://www.hetzner.com/cloud) for affordable, reliable VPS hosting
- [Blink Shell](https://blink.sh/) for the best iOS SSH/Mosh client
- [geoip-shell](https://github.com/friendly-bits/geoip-shell) for country-based firewall blocking
