#!/usr/bin/env bash
# Pan CLI + Pan Test installer for macOS and Linux. Run it again to update.
#   curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
# Options: --check (report only), --ai claude,codex,grok, --no-python, --no-browser, --no-skills, --help
#   curl -fsSL <url> | bash -s -- --check
#
# Everything is inside main(): a download cut in half runs nothing. Commands read from /dev/null so that they
# cannot swallow the rest of a piped script.
set -u

NODE_MAJOR=24
REGISTRY=https://registry.npmjs.org
CLI=@pan-stack/cli
TEST=@pan-stack/test
PAN_DIR="${PAN_HOME:-$HOME/.pan}"
FAILED=0
PATH_ADDED=0
NVM=

if [ -t 1 ]; then B=$'\033[1m'; G=$'\033[32m'; Y=$'\033[33m'; R=$'\033[31m'; N=$'\033[0m'; else B=; G=; Y=; R=; N=; fi
step() { printf '\n%s%s%s\n' "$B" "$1" "$N"; }
ok() { printf '  %s✓%s %s\n' "$G" "$N" "$1"; }
warn() { printf '  %s!%s %s\n' "$Y" "$N" "$1"; }
fail() { printf '  %s✗%s %s\n' "$R" "$N" "$1"; FAILED=1; }
have() { command -v "$1" >/dev/null 2>&1; }

usage() {
  cat <<'TXT'
Usage: install.sh [options]
  --check        Show what is installed and what is missing. Changes nothing.
  --ai LIST      Also install AI tools: claude, codex, grok (comma separated), or none.
                 Without this option the script asks once when no AI tool is installed.
  --no-python    Skip Python and its packages.
  --no-browser   Skip the Chromium download for Playwright.
  --no-skills    Skip the PAN skills for AI tools.
TXT
}

# Runs a command as root when possible. Returns 1 without running it when it is not.
as_root() {
  if [ "$(id -u)" = 0 ]; then "$@" </dev/null
  elif have sudo && { sudo -n true 2>/dev/null || [ -e /dev/tty ] && [ -z "${CI:-}" ]; }; then sudo "$@" </dev/null
  else return 1; fi
}

pkg_install() {
  if have apt-get; then as_root env DEBIAN_FRONTEND=noninteractive sh -c 'apt-get update -qq && apt-get install -y -qq "$@"' sh "$@"
  elif have dnf; then as_root dnf install -y -q "$@"
  elif have yum; then as_root yum install -y -q "$@"
  elif have zypper; then as_root zypper -n -q install "$@"
  elif have pacman; then as_root pacman -S --noconfirm --needed "$@"
  else return 1; fi
}

# Adds a folder to PATH now and in the shell start-up files (once).
add_path() {
  case ":$PATH:" in *":$1:"*) ;; *) PATH="$1:$PATH"; export PATH ;; esac
  case ":$USER_PATH:" in *":$1:"*) return ;; esac # new terminals have it already
  # nvm puts its default Node.js on PATH by itself; a fixed version folder here would block later nvm changes
  if [ -n "$NVM" ]; then case "$1" in "$NVM_DIR"/*) grep -qs 'nvm\.sh' "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.profile" "$HOME/.zprofile" && return ;; esac; fi
  local file line="export PATH=\"$1:\$PATH\""
  for file in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.profile"; do
    case "$file" in
      */.zshrc) [ "$OS" = darwin ] || [ -f "$file" ] || continue ;;
      */.bashrc) [ "$OS" = linux ] || [ -f "$file" ] || continue ;;
    esac
    if ! grep -qsF "$1" "$file"; then printf '\n# Pan\n%s\n' "$line" >>"$file" && PATH_ADDED=1; fi
  done
}

sha256() { if have sha256sum; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }

node_major() { have node && node -p 'process.versions.node.split(".")[0]' 2>/dev/null </dev/null || echo 0; }

# nvm users keep one Node.js manager: use it instead of adding a second Node.js next to it.
find_nvm() {
  local dir file
  for dir in "${NVM_DIR:-}" "$HOME/.nvm" "${XDG_CONFIG_HOME:-$HOME/.config}/nvm"; do
    [ -n "$dir" ] && [ -d "$dir" ] || continue
    for file in "$dir/nvm.sh" /opt/homebrew/opt/nvm/nvm.sh /usr/local/opt/nvm/nvm.sh; do
      if [ -s "$file" ]; then NVM_DIR=$dir; export NVM_DIR; NVM=$file; return 0; fi
    done
  done
  return 1
}
# Loads nvm and makes sure new terminals get Node.js 24 or later. A newer default stays as it is.
use_nvm() {
  local major
  set +u # nvm reads unset variables
  # shellcheck disable=SC1090
  . "$NVM" --no-use </dev/null || { set -u; return 1; }
  major=$(nvm version default 2>/dev/null </dev/null | sed -n 's/^v\([0-9]*\).*/\1/p')
  if [ "${major:-0}" -ge "$NODE_MAJOR" ]; then nvm use --silent default </dev/null
  else
    [ -z "$major" ] || warn "nvm default is Node.js $major. Node.js $NODE_MAJOR becomes the default; the old one stays: nvm use $major"
    nvm install "$NODE_MAJOR" --no-progress </dev/null && nvm alias default "$NODE_MAJOR" >/dev/null </dev/null && nvm use --silent "$NODE_MAJOR" </dev/null
  fi
  major=$?
  set -u
  hash -r
  [ "$major" = 0 ] && [ "$(node_major)" -ge "$NODE_MAJOR" ]
}

# Node.js goes to ~/.pan/node, for this user only: no administrator rights, no change to a Node.js you already have.
install_node() {
  local base="https://nodejs.org/dist/latest-v$NODE_MAJOR.x" tmp sums name want
  if [ "$OS" = linux ] && { ls /lib/libc.musl-*.so.1 >/dev/null 2>&1 || ldd /bin/ls 2>&1 | grep -q musl; }; then
    fail "This Linux has no glibc (Alpine?). Install Node.js $NODE_MAJOR or later yourself, then run this script again."
    return 1
  fi
  tmp=$(mktemp -d) || return 1
  sums=$(curl -fsSL --retry 3 "$base/SHASUMS256.txt") || { fail 'Could not reach nodejs.org.'; rm -rf "$tmp"; return 1; }
  name=$(printf '%s\n' "$sums" | awk -v s="-$OS-$ARCH.tar.gz" 'substr($2, length($2) - length(s) + 1) == s { print $2; exit }')
  want=$(printf '%s\n' "$sums" | awk -v n="$name" '$2 == n { print $1; exit }')
  [ -n "$name" ] || { fail "Node.js has no build for $OS-$ARCH."; rm -rf "$tmp"; return 1; }
  if ! curl -fSL --retry 3 --progress-bar -o "$tmp/node.tgz" "$base/$name"; then fail 'Node.js download failed.'; rm -rf "$tmp"; return 1; fi
  if [ "$(sha256 "$tmp/node.tgz")" != "$want" ]; then fail 'The Node.js download does not match its checksum.'; rm -rf "$tmp"; return 1; fi
  rm -rf "$PAN_DIR/node.new"
  if ! { mkdir -p "$PAN_DIR/node.new" && tar -xzf "$tmp/node.tgz" -C "$PAN_DIR/node.new" --strip-components 1; }; then
    fail 'Could not unpack Node.js.'; rm -rf "$tmp" "$PAN_DIR/node.new"; return 1
  fi
  rm -rf "$PAN_DIR/node" && mv "$PAN_DIR/node.new" "$PAN_DIR/node"
  rm -rf "$tmp"
  add_path "$PAN_DIR/node/bin"
  hash -r
}

# A Node.js installed by root keeps global packages where this user cannot write.
fix_npm_prefix() {
  local prefix
  prefix=$(npm prefix -g </dev/null 2>/dev/null)
  if [ -w "$prefix/lib/node_modules" ] || { [ ! -e "$prefix/lib/node_modules" ] && [ -w "$prefix" ]; }; then
    add_path "$prefix/bin"
    return
  fi
  npm config set prefix "$HOME/.npm-global" </dev/null && mkdir -p "$HOME/.npm-global/lib" && add_path "$HOME/.npm-global/bin"
  ok 'Global npm packages now go to ~/.npm-global (no administrator rights needed)'
}

installed_version() { node -p 'require(process.argv[1]).version' "$(npm root -g </dev/null 2>/dev/null)/$1/package.json" 2>/dev/null </dev/null; }

npm_package() {
  local name=$1 now latest
  now=$(installed_version "$name")
  latest=$(npm view "$name" version "--@pan-stack:registry=$REGISTRY" </dev/null 2>/dev/null)
  if [ -n "$now" ] && [ "$now" = "$latest" ]; then ok "$name $now (latest)"; return; fi
  if npm install -g "$name@${latest:-latest}" "--@pan-stack:registry=$REGISTRY" --no-audit --no-fund --loglevel=error </dev/null; then
    ok "$name ${now:+$now → }$(installed_version "$name")"
  else fail "$name could not be installed. The npm message is above."; fi
}

python_ok() {
  # macOS: /usr/bin/python3 is a placeholder that opens an install window until the developer tools are there
  if [ "$OS" = darwin ] && [ "$(command -v python3)" = /usr/bin/python3 ] && ! xcode-select -p >/dev/null 2>&1; then return 1; fi
  have python3 && python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' </dev/null 2>/dev/null
}
git_ok() {
  if [ "$OS" = darwin ] && [ "$(command -v git)" = /usr/bin/git ] && ! xcode-select -p >/dev/null 2>&1; then return 1; fi
  have git
}
py_packages() { python3 -c 'import yaml; from importlib.metadata import version; print(version("playwright"))' </dev/null 2>/dev/null; }
playwright_cli() { printf '%s/%s/node_modules/playwright/cli.js' "$(npm root -g </dev/null 2>/dev/null)" "$TEST"; }
chromium_ok() {
  local cli; cli=$(playwright_cli)
  [ -f "$cli" ] || return 1
  # shellcheck disable=SC2016
  node -e 'const { createRequire } = require("module"); const fs = require("fs"); process.exit(fs.existsSync(createRequire(process.argv[1])("playwright").chromium.executablePath()) ? 0 : 1)' "$cli" </dev/null 2>/dev/null
}

install_git_python() {
  local want=()
  git_ok || want+=(git)
  if [ "$PYTHON" = 1 ]; then
    python_ok || want+=(python3)
    if [ "$OS" = linux ] && ! { python_ok && python3 -m pip --version >/dev/null 2>&1 </dev/null; }; then want+=(python3-pip); fi
  fi
  [ ${#want[@]} -gt 0 ] || return 0
  if [ "$OS" = darwin ]; then
    if have brew; then
      git_ok || brew install git </dev/null
      [ "$PYTHON" = 0 ] || python_ok || brew install python </dev/null
    else
      xcode-select --install >/dev/null 2>&1
      warn 'Apple shows a window to install Git and Python. Confirm it, wait until it finishes, then run this script again.'
    fi
  else
    if have pacman; then want=("${want[@]/python3-pip/python-pip}"); want=("${want[@]/#python3/python}"); fi
    pkg_install "${want[@]}" || warn "These packages need administrator rights. Ask your administrator to install: ${want[*]}"
  fi
  hash -r
}

# AI tools come from their vendors' own installers, which also keep them up to date.
ai_tool() {
  local name=$1 bin=$2 url=$3 shell=$4
  if have "$bin"; then ok "$name is already installed"; return; fi
  if curl -fsSL --retry 3 "$url" -o "$TMP_AI" && "$shell" "$TMP_AI" </dev/null; then
    PATH="$HOME/.local/bin:$HOME/.grok/bin:$PATH"; hash -r
    if have "$bin"; then add_path "$(dirname "$(command -v "$bin")")"; ok "$name installed. Sign in with: $5"; return; fi
  fi
  warn "$name was not installed. Its installer: curl -fsSL $url | $shell"
}
install_ai() {
  local list=$1 answer
  if [ -z "$list" ]; then
    if have claude || have codex || have grok || [ -n "${CI:-}" ] || [ ! -t 1 ] || ! { : </dev/tty; } 2>/dev/null; then return; fi
    step 'AI tool'
    printf '  Pan works with these AI tools. Install one now?\n    1) Claude Code   2) Codex   3) Grok   Enter) not now\n  Your choice: '
    read -r answer </dev/tty || return
    case "$answer" in 1) list=claude ;; 2) list=codex ;; 3) list=grok ;; *) return ;; esac
  elif [ "$list" = none ]; then return
  else step 'AI tools'; fi
  TMP_AI=$(mktemp) || return
  case ",$list," in *,claude,*) ai_tool 'Claude Code' claude https://claude.ai/install.sh bash claude ;; esac
  case ",$list," in *,codex,*) CODEX_NON_INTERACTIVE=1 ai_tool Codex codex https://chatgpt.com/codex/install.sh sh 'codex login' ;; esac
  case ",$list," in *,grok,*) ai_tool Grok grok https://x.ai/cli/unified/install.sh bash 'grok login' ;; esac
  rm -f "$TMP_AI"
}

report() {
  local v
  step 'Result'
  v=$(node_major)
  if [ "$v" -ge "$NODE_MAJOR" ]; then ok "Node.js $(node -v </dev/null)"; else fail "Node.js $NODE_MAJOR or later"; fi
  if git_ok; then ok "Git $(git --version </dev/null | awk '{ print $3 }')"; else fail 'Git'; fi
  v=$(installed_version $CLI); if [ -n "$v" ]; then ok "Pan CLI $v"; else fail 'Pan CLI'; fi
  v=$(installed_version $TEST); if [ -n "$v" ]; then ok "Pan Test $v"; else fail 'Pan Test'; fi
  if [ "$BROWSER" = 1 ]; then if chromium_ok; then ok 'Chromium for Playwright'; else fail 'Chromium for Playwright'; fi; fi
  if [ "$PYTHON" = 1 ]; then
    if python_ok; then ok "Python $(python3 -c 'import platform; print(platform.python_version())' </dev/null)"; else fail 'Python 3.9 or later'; fi
    v=$(py_packages); if [ -n "$v" ]; then ok "Python packages: playwright $v, pyyaml"; else fail 'Python packages: playwright, pyyaml'; fi
  fi
}

main() {
  local check=0 ai=''
  PYTHON=1; BROWSER=1; SKILLS=1
  while [ $# -gt 0 ]; do
    case "$1" in
      --check) check=1 ;;
      --ai) ai=${2:-}; [ $# -gt 1 ] && shift ;;
      --ai=*) ai=${1#--ai=} ;;
      --no-python) PYTHON=0 ;;
      --no-browser) BROWSER=0 ;;
      --no-skills) SKILLS=0 ;;
      -h | --help) usage; return 0 ;;
      *) echo "Unknown option: $1" >&2; usage >&2; return 2 ;;
    esac
    shift
  done
  if [ "$(id -u)" = 0 ] && [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then
    echo 'Do not run this with sudo: everything would go to the root account and "pan" would not work in yours.' >&2
    echo 'Run the same command without sudo. The script asks for your password only if a system package needs it.' >&2
    return 1
  fi
  case "$(uname -s)" in Darwin) OS=darwin ;; Linux) OS=linux ;; *) echo 'Use install.ps1 on Windows.' >&2; return 2 ;; esac
  case "$(uname -m)" in arm64 | aarch64) ARCH=arm64 ;; x86_64 | amd64) ARCH=x64 ;; *) echo "Unsupported processor: $(uname -m)" >&2; return 2 ;; esac
  # Rosetta: a translated shell on Apple silicon reports x86_64
  if [ "$OS" = darwin ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ]; then ARCH=arm64; fi
  USER_PATH=$PATH
  for dir in "$PAN_DIR/node/bin" "$HOME/.npm-global/bin" "$HOME/.local/bin" /opt/homebrew/bin /usr/local/bin; do
    [ -d "$dir" ] && case ":$PATH:" in *":$dir:"*) ;; *) PATH="$dir:$PATH" ;; esac
  done
  # --check only looks: take the default version of nvm from its folder
  if [ ! -x "$PAN_DIR/node/bin/node" ] && find_nvm && [ "$check" = 1 ]; then
    # shellcheck disable=SC1090
    dir=$(set +u; . "$NVM" --no-use </dev/null >/dev/null 2>&1; nvm which default 2>/dev/null </dev/null)
    if [ -x "$dir" ]; then PATH="$(dirname "$dir"):$PATH"; fi
  fi
  export PATH
  if [ "$check" = 1 ]; then report; return "$FAILED"; fi

  step "Node.js $NODE_MAJOR or later"
  local major; major=$(node_major)
  if [ -n "$NVM" ]; then
    if use_nvm; then ok "Node.js $(node -v </dev/null) from nvm (default: $(cat "$NVM_DIR/alias/default" 2>/dev/null))"
    else NVM=; warn "nvm could not provide Node.js $NODE_MAJOR. Using a separate copy for Pan."; fi
    major=$(node_major)
  fi
  if [ -n "$NVM" ]; then :
  elif [ "$major" -ge "$NODE_MAJOR" ]; then ok "Node.js $(node -v </dev/null)"
  else
    [ "$major" = 0 ] || warn "Node.js $(node -v </dev/null) is too old for Pan. It stays installed; new terminals use the new one first."
    install_node && ok "Node.js $(node -v </dev/null) in $PAN_DIR/node"
  fi
  if [ "$(node_major)" -lt "$NODE_MAJOR" ]; then report; return 1; fi

  step 'Git and Python'
  install_git_python
  if git_ok; then ok "$(git --version </dev/null)"; fi
  if [ "$PYTHON" = 1 ] && python_ok; then ok "$(python3 --version </dev/null)"; fi

  step 'Pan CLI and Pan Test'
  fix_npm_prefix
  npm_package $CLI
  npm_package $TEST
  hash -r

  if [ "$BROWSER" = 1 ]; then
    step 'Chromium for Playwright'
    if chromium_ok; then ok 'Already downloaded'
    else
      node "$(playwright_cli)" install chromium </dev/null
      # libraries Chromium needs; Playwright knows the list for Debian and Ubuntu
      if [ "$OS" = linux ] && have apt-get; then as_root env "PATH=$PATH" node "$(playwright_cli)" install-deps chromium >/dev/null 2>&1 || warn "If Chromium does not start, run: sudo npx playwright install-deps chromium"; fi
    fi
  fi

  if [ "$PYTHON" = 1 ] && python_ok; then
    step 'Python packages'
    if [ -n "$(py_packages)" ]; then ok "playwright $(py_packages), pyyaml"
    else
      # Ubuntu and Debian ship Python without pip. Get it for this user only, so no administrator password is needed
      python3 -m pip --version >/dev/null 2>&1 || curl -fsSL https://bootstrap.pypa.io/get-pip.py | python3 - --user --break-system-packages -q 2>/dev/null || warn 'pip is missing. Run: sudo apt-get install python3-pip'
      python3 -m pip install --user -q playwright pyyaml </dev/null 2>/dev/null || python3 -m pip install --user -q --break-system-packages playwright pyyaml </dev/null
    fi
  fi

  install_ai "$ai"

  if [ "$SKILLS" = 1 ] && have pan; then
    step 'PAN skills for AI tools'
    local tool agent=''
    for tool in claude codex grok cursor-agent copilot gemini opencode; do ! have "$tool" || agent=$tool; done
    if [ -z "$agent" ]; then ok 'No AI tool yet. After you install one, run: pan harness setup'
    else pan harness setup --all </dev/null || warn 'Skills were not installed. Run later: pan harness setup'; fi
  fi

  report
  echo
  if [ "$FAILED" = 0 ]; then printf '%sReady.%s ' "$G" "$N"; else printf '%sSome items are missing. Fix them, then run this script again.%s ' "$Y" "$N"; fi
  if [ "$PATH_ADDED" = 1 ]; then echo 'Open a new terminal, then try: pan --version'; else echo 'Try: pan --version'; fi
  return "$FAILED"
}

main "$@"
