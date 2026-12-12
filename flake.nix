# ABOUTME: Nix flake for Bootstrap Dev Server Environment
# ABOUTME: Provides dev shells and the dev-env profile with Claude Code, herdr, Python, Node.js, and CLI tools
{
  description = "Bootstrap Dev Server Environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    # Claude Code with auto-updates
    claude-code-nix = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # acmd + acm, pinned by flake.lock. Private: the GitHub mirror of the GitLab
    # project, fetched with the read-only token in the user's nix.conf
    # `access-tokens` (github.com=...). Upgrade by MR:
    #   nix flake lock --update-input agentic-coding-monitor
    agentic-coding-monitor = {
      url = "github:fxmartin/agentic-coding-monitor";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, flake-utils, claude-code-nix, agentic-coding-monitor }:
    let
      # herdr 0.9.3, the fleet version, ahead of nixpkgs. The remote jump
      # (`herdr --remote`) and `herdr machine add` need equal versions on both
      # ends, and the XPS and both Macs run 0.9.3. Same approach as nix-install's
      # darwin/configuration.nix: upstream's own release binary, pinned by hash,
      # no source build (it is static-pie, so nothing to patch).
      # Drop this overlay once the fleet moves to a version nixpkgs ships.
      herdrOverlay = final: prev: {
        herdr =
          if prev.stdenv.hostPlatform.system == "x86_64-linux" then
            prev.stdenvNoCC.mkDerivation rec {
              pname = "herdr";
              version = "0.9.3";
              src = prev.fetchurl {
                url = "https://github.com/herdrdev/herdr/releases/download/v${version}/herdr-linux-x86_64";
                hash = "sha256-GKjcZfHC+khYhDRDVt6hz9kRxvBs9G+njhk/QIf026c=";
              };
              dontUnpack = true;
              installPhase = ''
                runHook preInstall
                install -Dm755 "$src" "$out/bin/herdr"
                runHook postInstall
              '';
              meta = prev.herdr.meta // {
                platforms = [ "x86_64-linux" ];
              };
            }
          else
            prev.herdr;
      };
    in
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [ herdrOverlay ];
        };

        # Defined once: devShells.default and packages.dev-env both consume it,
        # so the interactive shell and the installed profile cannot drift.
        devPackages = [
          # Claude Code
          claude-code-nix.packages.${system}.claude-code

          # Agent multiplexer - keeps coding agents in persistent panes
          pkgs.herdr

          # acmd (the daemon the XPS overlay reads) and the acm CLI
          agentic-coding-monitor.packages.${system}.acm

          # Core CLI tools
          pkgs.git
          pkgs.curl
          pkgs.wget
          pkgs.jq
          pkgs.yq
          pkgs.ripgrep
          pkgs.mgrep     # Multi-line grep
          pkgs.fd
          pkgs.bat
          pkgs.eza
          pkgs.fzf
          pkgs.tree
          pkgs.htop
          pkgs.btop
          pkgs.gotop  # Terminal-based graphical activity monitor

          # Modern CLI replacements
          pkgs.sd        # Intuitive find & replace (sed alternative)
          pkgs.dust      # Visual disk usage (du alternative)
          pkgs.choose    # Human-friendly column select (cut/awk alternative)
          pkgs.xh        # Friendly HTTP client (curl alternative)

          # Editors
          pkgs.neovim

          # Shell enhancements
          pkgs.zsh
          pkgs.zsh-autosuggestions
          pkgs.zsh-syntax-highlighting
          pkgs.tmux
          pkgs.zoxide
          pkgs.starship
          pkgs.direnv

          # Version Control
          pkgs.git-lfs  # Git Large File Storage

          # Python
          pkgs.python3
          pkgs.python3Packages.pip
          pkgs.python3Packages.virtualenv
          pkgs.uv  # Fast Python package installer

          # Python Development Tools
          pkgs.ruff    # Fast Python linter and formatter
          pkgs.black   # Python code formatter
          pkgs.python3Packages.isort   # Import statement organizer
          pkgs.python3Packages.mypy    # Static type checker
          pkgs.python3Packages.pylint        # Comprehensive linter
          pkgs.python3Packages.flake8        # Style guide enforcement
          pkgs.python3Packages.flake8-bugbear # Additional flake8 bug checks

          # Python Testing & Debugging
          pkgs.python3Packages.pytest        # Testing framework
          pkgs.python3Packages.pytest-asyncio # Async test support for FastAPI
          pkgs.python3Packages.pytest-cov    # Test coverage reporting
          pkgs.python3Packages.httpx         # Async HTTP client for testing
          pkgs.python3Packages.ipython       # Enhanced REPL for debugging
          pkgs.python3Packages.rich          # Pretty terminal output
          pkgs.pre-commit                      # Git hooks for code quality

          # Node.js (pinned to v22 deliberately; the MCP constraint that forced it is gone)
          pkgs.nodejs_22

          # React/Frontend Development
          pkgs.bun                                    # Fast JS runtime/bundler
          pkgs.pnpm                                   # Efficient package manager
          pkgs.typescript                             # TypeScript compiler
          pkgs.typescript-language-server             # LSP for editors
          pkgs.eslint                                 # JS/TS linting
          pkgs.prettier                               # Code formatting

          # Nix Development
          pkgs.nil              # Nix LSP for editor integration
          pkgs.nixfmt           # Nix code formatter (RFC style)
          pkgs.nix-tree         # Visualize Nix store dependencies
          pkgs.nix-diff         # Compare Nix derivations

          # Shell Development
          pkgs.shfmt  # Shell script formatter
          pkgs.bats   # Bash Automated Testing System

          # General Development Tools
          pkgs.just       # Modern task runner (make alternative)
          pkgs.watchexec  # File watcher for auto-reload
          pkgs.tokei      # Code statistics by language
          pkgs.difftastic # Structural diff (syntax-aware)

          # Container tools
          pkgs.podman
          pkgs.podman-compose

          # Network tools
          pkgs.httpie
          pkgs.websocat

          # Email (msmtp for sending via SMTP relay)
          pkgs.msmtp

          # Development utilities
          pkgs.gh  # GitHub CLI
          pkgs.glab  # GitLab CLI (local-ci-cd GitLab, via GITLAB_HOST)
          pkgs.hcloud  # Hetzner Cloud CLI
          pkgs.lazygit
          pkgs.delta  # Git diff viewer

          # Linting & testing
          pkgs.shellcheck  # Shell script linter

          # sdlc fleet worker: fleet-bootstrap.sh refuses without both scanners
          # (a missing one would pass the coverage gate as SKIPPED), and Go
          # repos such as agentic-coding-monitor need go for their preflight. gcc is there for cgo: `go test -race`
          # (the repos' `make test`) fails without a C compiler.
          # semgrep goes in as its bin/ only: as a shell input its python3.14
          # deps land on PYTHONPATH and break the sdlc uv tool (python3.12).
          (pkgs.runCommand "semgrep-bin" { } ''
            mkdir -p $out/bin
            ln -s ${pkgs.semgrep}/bin/semgrep $out/bin/semgrep
          '')
          pkgs.osv-scanner
          pkgs.go
          pkgs.gcc

          # Documentation tools
          pkgs.glow  # Terminal markdown renderer

          # Database tools
          pkgs.sqlite
          pkgs.postgresql  # PostgreSQL client (psql)
          pkgs.redis       # Redis CLI

          # Build essentials
          pkgs.gnumake
          pkgs.pkg-config
          pkgs.cmake

          # Data processing
          pkgs.miller   # CSV/JSON/tabular data swiss army knife
          pkgs.csvkit   # CSV manipulation suite

          # Security & secrets
          pkgs.gnupg    # GPG for commit signing
          pkgs.sops     # Encrypted secrets management
          pkgs.age      # Modern file encryption (used with SOPS)

          # Network security
          pkgs.nmap     # Network discovery and security auditing

          # Productivity
          pkgs.hyperfine  # CLI benchmarking
          pkgs.ncdu       # Disk usage analyzer
          pkgs.tldr       # Simplified man pages
          pkgs.entr       # Run commands when files change
        ];
      in
      {
        # The same toolset as devShells.default, installable as the user's
        # default Nix profile (`nix profile install .#dev-env`) so it is on PATH
        # in every context, not only inside `dev`.
        # Only /bin and /share are linked: Python/Node library trees from
        # unrelated packages would collide in a merged profile for no benefit.
        packages.dev-env = pkgs.buildEnv {
          name = "dev-env";
          paths = devPackages;
          pathsToLink = [ "/bin" "/share" ];
        };

        # Default dev shell
        devShells.default = pkgs.mkShell {
          name = "dev-server";

          buildInputs = devPackages;

          shellHook = ''
            # Handle Ghostty terminal - fallback if terminfo missing
            if [[ "$TERM" == "xterm-ghostty" ]] && ! infocmp xterm-ghostty &>/dev/null 2>&1; then
              export TERM=xterm-256color
            fi

            export EDITOR=nvim
            export VISUAL=nvim

            # Launch zsh only for interactive shells, not when running commands
            # Check: terminal attached, no command string, not already launched
            if [[ -t 0 && -t 1 && -z "''${BASH_EXECUTION_STRING:-}" && -z "''${__NIX_DEV_ZSH_LAUNCHED:-}" ]]; then
              echo ""
              echo "🚀 Dev Server Environment Loaded"
              echo "   Claude: $(claude --version 2>/dev/null || echo 'run: claude')"
              echo "   Python: $(python3 --version)"
              echo "   Node:   $(node --version)"
              echo ""
              export __NIX_DEV_ZSH_LAUNCHED=1
              exec zsh
            fi
          '';
        };

        # Minimal shell (just Claude + basics)
        devShells.minimal = pkgs.mkShell {
          name = "minimal";
          buildInputs = [
            claude-code-nix.packages.${system}.claude-code
            pkgs.git
            pkgs.curl
            pkgs.jq
            pkgs.ripgrep
            pkgs.neovim
            pkgs.gotop
            pkgs.shellcheck
          ];

          shellHook = ''
            # Handle Ghostty terminal - fallback if terminfo missing
            if [[ "$TERM" == "xterm-ghostty" ]] && ! infocmp xterm-ghostty &>/dev/null 2>&1; then
              export TERM=xterm-256color
            fi
          '';
        };

        # Python-focused shell
        devShells.python = pkgs.mkShell {
          name = "python-dev";
          buildInputs = [
            claude-code-nix.packages.${system}.claude-code
            pkgs.python3
            pkgs.python3Packages.pip
            pkgs.python3Packages.virtualenv
            pkgs.uv
            # Python Development Tools
            pkgs.ruff
            pkgs.black
            pkgs.python3Packages.isort
            pkgs.python3Packages.mypy
            pkgs.python3Packages.pylint
            # Core tools
            pkgs.git
            pkgs.git-lfs
            pkgs.neovim
            pkgs.gotop
            pkgs.shellcheck
          ];

          shellHook = ''
            # Handle Ghostty terminal - fallback if terminfo missing
            if [[ "$TERM" == "xterm-ghostty" ]] && ! infocmp xterm-ghostty &>/dev/null 2>&1; then
              export TERM=xterm-256color
            fi
          '';
        };
      });
}
