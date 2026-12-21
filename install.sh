#!/usr/bin/env bash
set -euo pipefail

# Additively links this git repository under the "Namek-ai-stack" namespace without copying
# or overwriting any existing skills, folders, or symlinks.
#
# Usage:
#   ./install.sh
#   ./install.sh --claude-config-dir ~/.claude_personal
#   ./install.sh --uninstall

STACK_NAME="Namek-ai-stack"
HUB_MANIFEST_PATH="~/.agents/skills/$STACK_NAME"

CLAUDE_CONFIG_DIR_ARG=""
SKIP_ANTIGRAVITY=0
SKIP_CLAUDE=0
UNINSTALL=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --claude-config-dir)
      [[ $# -ge 2 ]] || { echo "Error: --claude-config-dir requires a path" >&2; exit 1; }
      CLAUDE_CONFIG_DIR_ARG="$2"
      shift 2
      ;;
    --skip-antigravity)
      SKIP_ANTIGRAVITY=1
      shift
      ;;
    --skip-claude)
      SKIP_CLAUDE=1
      shift
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    -h|--help)
      sed -n '3,11p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_SKILLS_ROOT="$SCRIPT_DIR/.agents/skills"

if [[ ! -d "$REPO_SKILLS_ROOT" ]]; then
  echo "Error: Skills directory not found at $REPO_SKILLS_ROOT" >&2
  exit 1
fi

ensure_safe_real_parent_dir() {
  local base_dir="$1"
  local skills_dir="$2"
  local create_if_missing="$3"

  local dir_to_check
  for dir_to_check in "$base_dir" "$skills_dir"; do
    if [[ -L "$dir_to_check" ]]; then
      local target
      target="$(readlink "$dir_to_check")"
      echo "  [warn]    Skipping $skills_dir: $dir_to_check is itself a symlink (target: $target)." >&2
      echo "            Refusing to write inside another linked directory. Convert it to a real folder with per-stack symlinks to combine multiple stacks." >&2
      return 1
    fi
  done

  if [[ ! -d "$skills_dir" ]]; then
    if [[ "$create_if_missing" == "1" ]]; then
      mkdir -p "$skills_dir"
    else
      return 1
    fi
  fi

  return 0
}

set_additive_stack_link() {
  local base_dir="$1"
  local skills_dir="$2"
  local target_path="$3"
  local link_path="$skills_dir/$STACK_NAME"

  if [[ $UNINSTALL -eq 1 ]]; then
    if ! ensure_safe_real_parent_dir "$base_dir" "$skills_dir" "0"; then
      if [[ ! -e "$skills_dir" && ! -L "$skills_dir" ]]; then
        echo "  [skip]    $link_path (parent directory does not exist)"
      fi
      return 1
    fi

    if [[ ! -e "$link_path" && ! -L "$link_path" ]]; then
      echo "  [skip]    $link_path (not present)"
      return 0
    fi

    if [[ -L "$link_path" ]]; then
      local current_target
      current_target="$(readlink "$link_path")"
      if [[ "${current_target%/}" == "${target_path%/}" ]]; then
        rm "$link_path"
        echo "  [removed] $link_path"
        return 0
      fi
    fi

    echo "  [warn]    Leaving $link_path untouched (it does not link to $target_path)." >&2
    return 1
  fi

  if ! ensure_safe_real_parent_dir "$base_dir" "$skills_dir" "1"; then
    return 1
  fi

  if [[ -L "$link_path" ]]; then
    local current_target
    current_target="$(readlink "$link_path")"
    if [[ "${current_target%/}" == "${target_path%/}" ]]; then
      echo "  [ok]      $link_path -> $target_path"
      return 0
    fi
    echo "  [warn]    Skipping $link_path: already exists as symlink to $current_target. Refusing to overwrite." >&2
    return 1
  elif [[ -e "$link_path" ]]; then
    echo "  [warn]    Skipping $link_path: already exists as a file or folder. Refusing to overwrite." >&2
    return 1
  fi

  ln -s "$target_path" "$link_path"
  echo "  [linked]  $link_path -> $target_path"
  return 0
}

update_antigravity_manifest() {
  local config_dir="$HOME/.gemini/config"
  local manifest="$config_dir/skills.json"

  if [[ $UNINSTALL -eq 1 ]]; then
    if [[ ! -f "$manifest" ]]; then
      echo "  [skip]    $manifest (does not exist)"
      return
    fi
    if [[ ! -s "$manifest" ]]; then
      echo "  [skip]    $manifest (empty)"
      return
    fi
    if command -v python3 >/dev/null 2>&1; then
      python3 - "$manifest" "$HUB_MANIFEST_PATH" <<'PY'
import json, sys
path, hub = sys.argv[1], sys.argv[2]
try:
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)
except Exception as e:
    print(f"  [warn]    Leaving {path} untouched (failed to parse JSON: {e})", file=sys.stderr)
    sys.exit(0)
entries = data.get("entries")
if not isinstance(entries, list):
    print(f"  [skip]    {path} (no entries)")
    sys.exit(0)
remaining = [e for e in entries if not (isinstance(e, dict) and str(e.get("path", "")).rstrip("/") == hub)]
if len(remaining) == len(entries):
    print(f'  [skip]    {path} does not list "{hub}"')
    sys.exit(0)
data["entries"] = remaining
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
print(f'  [updated] {path} (removed "{hub}", kept {len(remaining)} other entry/entries)')
PY
    elif command -v node >/dev/null 2>&1; then
      node - "$manifest" "$HUB_MANIFEST_PATH" <<'JS'
const fs = require("fs");
const [manifestPath, hub] = process.argv.slice(2);
let data;
try {
  data = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
} catch (e) {
  console.error(`  [warn]    Leaving ${manifestPath} untouched (failed to parse JSON: ${e.message})`);
  process.exit(0);
}
if (!Array.isArray(data.entries)) {
  console.log(`  [skip]    ${manifestPath} (no entries)`);
  process.exit(0);
}
const remaining = data.entries.filter(e => !(e && typeof e.path === "string" && e.path.replace(/\/+$/, "") === hub));
if (remaining.length === data.entries.length) {
  console.log(`  [skip]    ${manifestPath} does not list "${hub}"`);
  process.exit(0);
}
data.entries = remaining;
fs.writeFileSync(manifestPath, JSON.stringify(data, null, 2) + "\n", "utf8");
console.log(`  [updated] ${manifestPath} (removed "${hub}", kept ${remaining.length} other entry/entries)`);
JS
    else
      echo "  [warn]    Neither python3 nor node is installed; remove \"$HUB_MANIFEST_PATH\" from $manifest manually." >&2
    fi
    return
  fi

  mkdir -p "$config_dir"

  if [[ ! -e "$manifest" ]]; then
    cat > "$manifest" <<EOF
{
  "entries": [
    {
      "path": "$HUB_MANIFEST_PATH"
    }
  ]
}
EOF
    echo "  [created] $manifest (added \"$HUB_MANIFEST_PATH\")"
    return
  fi

  if [[ ! -s "$manifest" ]]; then
    echo "  [warn]    Skipping $manifest: file already exists and is empty. Refusing to overwrite." >&2
    return
  fi

  if command -v python3 >/dev/null 2>&1; then
    python3 - "$manifest" "$HUB_MANIFEST_PATH" <<'PY'
import json, sys
path, hub = sys.argv[1], sys.argv[2]
try:
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)
except Exception as e:
    print(f"  [warn]    Skipping {path}: failed to parse existing JSON ({e}). Refusing to overwrite.", file=sys.stderr)
    sys.exit(0)
entries = data.setdefault("entries", [])
if not isinstance(entries, list):
    print(f'  [warn]    Skipping {path}: "entries" is not an array. Refusing to overwrite.', file=sys.stderr)
    sys.exit(0)
if any(isinstance(e, dict) and str(e.get("path", "")).rstrip("/") == hub for e in entries):
    print(f'  [ok]      {path} already includes "{hub}"')
else:
    entries.append({"path": hub})
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    print(f'  [updated] {path} (added "{hub}")')
PY
  elif command -v node >/dev/null 2>&1; then
    node - "$manifest" "$HUB_MANIFEST_PATH" <<'JS'
const fs = require("fs");
const [manifestPath, hub] = process.argv.slice(2);
let data;
try {
  data = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
} catch (e) {
  console.error(`  [warn]    Skipping ${manifestPath}: failed to parse existing JSON (${e.message}). Refusing to overwrite.`);
  process.exit(0);
}
if (data.entries === undefined) data.entries = [];
if (!Array.isArray(data.entries)) {
  console.error(`  [warn]    Skipping ${manifestPath}: "entries" is not an array. Refusing to overwrite.`);
  process.exit(0);
}
const exists = data.entries.some(e => e && typeof e.path === "string" && e.path.replace(/\/+$/, "") === hub);
if (exists) {
  console.log(`  [ok]      ${manifestPath} already includes "${hub}"`);
} else {
  data.entries.push({ path: hub });
  fs.writeFileSync(manifestPath, JSON.stringify(data, null, 2) + "\n", "utf8");
  console.log(`  [updated] ${manifestPath} (added "${hub}")`);
}
JS
  else
    echo "  [warn]    $manifest already exists and neither python3 nor node is installed." >&2
    echo "            Add {\"path\": \"$HUB_MANIFEST_PATH\"} to its \"entries\" array manually." >&2
  fi
}

action="Linking"
[[ $UNINSTALL -eq 1 ]] && action="Unlinking"
echo "$action $STACK_NAME from $SCRIPT_DIR (strictly additive, never overwrites)..."

echo ""
echo "[Universal / Codex] $HOME/.agents/skills/$STACK_NAME"
AGENTS_READY=0
if set_additive_stack_link "$HOME/.agents" "$HOME/.agents/skills" "$REPO_SKILLS_ROOT"; then
  AGENTS_READY=1
fi

if [[ $SKIP_CLAUDE -eq 0 ]]; then
  CLAUDE_ROOT="${CLAUDE_CONFIG_DIR_ARG:-${CLAUDE_CONFIG_DIR:-$HOME/.claude}}"
  if [[ -n "$CLAUDE_CONFIG_DIR_ARG" || -d "$CLAUDE_ROOT" ]]; then
    echo ""
    echo "[Claude Code] $CLAUDE_ROOT/skills/$STACK_NAME"
    set_additive_stack_link "$CLAUDE_ROOT" "$CLAUDE_ROOT/skills" "$SCRIPT_DIR" || true
  fi
fi

if [[ $SKIP_ANTIGRAVITY -eq 0 ]]; then
  echo ""
  echo "[Antigravity] $HOME/.gemini/config/skills.json"
  if [[ $UNINSTALL -eq 1 || $AGENTS_READY -eq 1 ]]; then
    update_antigravity_manifest
  else
    echo "  [warn]    Skipping $HOME/.gemini/config/skills.json because $HOME/.agents/skills/$STACK_NAME was not linked." >&2
  fi
fi

echo ""
echo "Done. Restart your agent session (or open a new thread in T3 Code) to pick up changes."
