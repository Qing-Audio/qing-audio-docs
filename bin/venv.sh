#!/usr/bin/env bash
# Manage and enter Python virtual environments under ~/Workspace/.venv[VER].
#
# Usage:
#   venv.sh                    # activate/create ~/Workspace/.venv
#   venv.sh --ver 12           # activate/create ~/Workspace/.venv12 using python3.12
#   venv.sh --ver 3.12         # same as --ver 12
#   venv.sh --ver 11 --no-shell # create only, do not spawn a subshell
#   venv.sh --exec python -V   # run a single command inside the venv (headless)
#   venv.sh --ver 12 -- sphinx-build --version  # same, using -- separator
#   venv.sh --list             # list ~/Workspace/.venv* directories
#   venv.sh --install          # install venv.sh and venv<N>.sh wrappers to ~/.local/bin
#   venv.sh --install --versions "11 12"  # install specific version wrappers
#   venv.sh --help             # show help

set -euo pipefail

WORKSPACE_DIR="${VENV_WORKSPACE:-$HOME/Workspace}"
VER=""
CREATE_ONLY=0
SYSTEM_SITE_PACKAGES=1
LIST_ONLY=0
INSTALL_MODE=0
INSTALL_DIR="${VENV_BIN_DIR:-$HOME/.local/bin}"
INSTALL_VERSIONS=""
EXEC_ARGS=()

usage() {
  cat <<'EOF'
Usage: venv.sh [options]

Options:
  --ver <ver>            Python minor version (e.g. 12 or 3.12) -> ~/Workspace/.venv12
  --workspace <dir>      Base directory for venvs (default: ~/Workspace)
  --no-system-site       Do not pass --system-site-packages when creating a new venv
  --no-shell             Create the venv if missing and exit without spawning a shell
  --exec <cmd> [args...] Run one command inside the venv without spawning a shell (headless)
  -- <cmd> [args...]     Alias for --exec
  --list                 List existing .venv* directories in the workspace
  --install              Install venv.sh and venv<N>.sh wrappers to ~/.local/bin
  --install-dir <dir>    Target directory for --install (default: ~/.local/bin)
  --versions "<list>"    Space-separated minor versions for --install (e.g. "11 12")
  -h, --help             Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ver)
      if [[ $# -lt 2 ]]; then
        echo "Error: --ver requires a value (e.g. 12 or 3.12)." >&2
        exit 1
      fi
      VER="$2"
      shift 2
      ;;
    --ver=*)
      VER="${1#*=}"
      shift
      ;;
    --workspace)
      if [[ $# -lt 2 ]]; then
        echo "Error: --workspace requires a directory path." >&2
        exit 1
      fi
      WORKSPACE_DIR="$2"
      shift 2
      ;;
    --no-system-site)
      SYSTEM_SITE_PACKAGES=0
      shift
      ;;
    --no-shell)
      CREATE_ONLY=1
      shift
      ;;
    --exec|--)
      shift
      if [[ $# -lt 1 ]]; then
        echo "Error: --exec / -- requires a command to run." >&2
        exit 1
      fi
      EXEC_ARGS=("$@")
      break
      ;;
    --list)
      LIST_ONLY=1
      shift
      ;;
    --install)
      INSTALL_MODE=1
      shift
      ;;
    --install-dir)
      if [[ $# -lt 2 ]]; then
        echo "Error: --install-dir requires a directory path." >&2
        exit 1
      fi
      INSTALL_DIR="$2"
      shift 2
      ;;
    --versions)
      if [[ $# -lt 2 ]]; then
        echo "Error: --versions requires a space-separated list (e.g. \"11 12\")." >&2
        exit 1
      fi
      INSTALL_VERSIONS="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ "$INSTALL_MODE" -eq 1 ]]; then
  SCRIPT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
  TARGET_MAIN="$INSTALL_DIR/venv.sh"
  mkdir -p "$INSTALL_DIR"

  if [[ "$SCRIPT_PATH" != "$TARGET_MAIN" ]]; then
    cp "$SCRIPT_PATH" "$TARGET_MAIN"
    chmod +x "$TARGET_MAIN"
    echo "Installed $TARGET_MAIN"
  else
    chmod +x "$TARGET_MAIN"
    echo "Already at $TARGET_MAIN"
  fi

  versions=()
  if [[ -n "$INSTALL_VERSIONS" ]]; then
    read -r -a versions <<< "$INSTALL_VERSIONS"
  else
    # Auto-detect from existing $WORKSPACE_DIR/.venv<digits> directories
    for d in "$WORKSPACE_DIR"/.venv[0-9]*; do
      if [[ -d "$d" ]]; then
        base="$(basename "$d")"
        versions+=("${base#.venv}")
      fi
    done
  fi

  for v in "${versions[@]}"; do
    norm="${v#3.}"
    if [[ ! "$norm" =~ ^[0-9]+$ ]]; then
      echo "Error: invalid version '$v' in --versions (expected e.g. 11, 12, or 3.12)." >&2
      exit 1
    fi
    wrapper="$INSTALL_DIR/venv${norm}.sh"
    cat > "$wrapper" <<EOF
#!/usr/bin/env bash
exec "$TARGET_MAIN" --ver $norm "\$@"
EOF
    chmod +x "$wrapper"
    echo "Installed $wrapper"
  done
  exit 0
fi

if [[ "$LIST_ONLY" -eq 1 ]]; then
  found=0
  for d in "$WORKSPACE_DIR"/.venv*; do
    if [[ -d "$d" ]]; then
      ver_str="unknown"
      if [[ -x "$d/bin/python" ]]; then
        ver_str="$("$d/bin/python" --version 2>&1)"
      fi
      printf "%s (%s)\n" "$d" "$ver_str"
      found=1
    fi
  done
  if [[ "$found" -eq 0 ]]; then
    echo "No .venv* directories found in $WORKSPACE_DIR"
  fi
  exit 0
fi

find_python() {
  local suffix="$1"
  local candidates=()
  if [[ -n "$suffix" ]]; then
    candidates=(
      "python3.${suffix}"
      "/opt/homebrew/bin/python3.${suffix}"
      "/usr/local/bin/python3.${suffix}"
    )
  else
    candidates=(
      "/opt/homebrew/bin/python3"
      "python3"
    )
  fi

  local c
  for c in "${candidates[@]}"; do
    if command -v "$c" >/dev/null 2>&1; then
      command -v "$c"
      return 0
    fi
    if [[ -x "$c" ]]; then
      echo "$c"
      return 0
    fi
  done
  return 1
}

SUFFIX=""
if [[ -n "$VER" ]]; then
  # Normalize "3.12" -> "12", accept "12" directly
  SUFFIX="${VER#3.}"
  if [[ ! "$SUFFIX" =~ ^[0-9]+$ ]]; then
    echo "Error: invalid --ver '$VER' (expected e.g. 11, 12, or 3.12)." >&2
    exit 1
  fi
  VENV_PATH="$WORKSPACE_DIR/.venv${SUFFIX}"
else
  VENV_PATH="$WORKSPACE_DIR/.venv"
fi

if [[ ! -d "$VENV_PATH" ]]; then
  PYTHON_BIN="$(find_python "$SUFFIX" || true)"
  if [[ -z "$PYTHON_BIN" ]]; then
    if [[ -n "$SUFFIX" ]]; then
      echo "Error: python3.${SUFFIX} not found in PATH, /opt/homebrew/bin, or /usr/local/bin." >&2
    else
      echo "Error: python3 not found." >&2
    fi
    exit 1
  fi

  mkdir -p "$WORKSPACE_DIR"
  venv_args=()
  if [[ "$SYSTEM_SITE_PACKAGES" -eq 1 ]]; then
    venv_args+=(--system-site-packages)
  fi

  echo "Creating virtual environment: $VENV_PATH (using $PYTHON_BIN)"
  if [[ ${#venv_args[@]} -gt 0 ]]; then
    "$PYTHON_BIN" -m venv "${venv_args[@]}" "$VENV_PATH"
  else
    "$PYTHON_BIN" -m venv "$VENV_PATH"
  fi
fi

if [[ ${#EXEC_ARGS[@]} -gt 0 ]]; then
  export VIRTUAL_ENV="$VENV_PATH"
  export PATH="$VENV_PATH/bin:$PATH"
  unset PYTHONHOME
  exec "${EXEC_ARGS[@]}"
fi

if [[ "$CREATE_ONLY" -eq 1 ]]; then
  echo "$VENV_PATH"
  exit 0
fi

if [[ ! -f "$VENV_PATH/bin/activate" ]]; then
  echo "Error: activate script missing at $VENV_PATH/bin/activate" >&2
  exit 1
fi

echo "Activating $VENV_PATH"
rc_tmp="$(mktemp)"
cat > "$rc_tmp" <<EOF
[[ -f /etc/profile ]] && source /etc/profile
[[ -f "$HOME/.bashrc" ]] && source "$HOME/.bashrc"
source "$VENV_PATH/bin/activate"
rm -f "$rc_tmp"
EOF

bash --rcfile "$rc_tmp"
