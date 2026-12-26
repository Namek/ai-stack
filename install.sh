#!/usr/bin/env bash
set -euo pipefail

# Additively links this git repository under the "namek-stack" namespace without copying
# or overwriting any existing skills, folders, or symlinks.
#
# Usage:
#   ./install.sh
#   ./install.sh --claude-config-dir ~/.claude_personal
#   ./install.sh --uninstall

STACK_NAME="namek-stack"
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

strip_trailing_slashes() {
  local p="$1"
  while [[ "$p" == */ && "$p" != "/" ]]; do
    p="${p%/}"
  done
  printf '%s' "$p"
}

ensure_safe_real_parent_dir() {
  local base_dir
  local skills_dir
  base_dir="$(strip_trailing_slashes "$1")"
  skills_dir="$(strip_trailing_slashes "$2")"
  local create_if_missing="$3"

  local dir_to_check
  for dir_to_check in "$base_dir" "$skills_dir"; do
    if [[ -L "$dir_to_check" ]]; then
      local target
      target="$(readlink "$dir_to_check" 2>/dev/null || true)"
      echo "  [warn]    Skipping $skills_dir: $dir_to_check is itself a symlink (target: $target)." >&2
      echo "            Refusing to write inside another linked directory. Convert it to a real folder with per-stack symlinks to combine multiple stacks." >&2
      return 1
    fi
  done

  if [[ ! -d "$skills_dir" ]]; then
    if [[ "$create_if_missing" == "1" ]]; then
      if ! mkdir -p "$skills_dir"; then
        echo "  [error]   Failed to create directory $skills_dir." >&2
        return 2
      fi
    else
      return 1
    fi
  fi

  return 0
}

set_additive_stack_link() {
  local base_dir
  local skills_dir
  base_dir="$(strip_trailing_slashes "$1")"
  skills_dir="$(strip_trailing_slashes "$2")"
  local target_path="$3"
  local link_path="${skills_dir%/}/$STACK_NAME"

  if [[ $UNINSTALL -eq 1 ]]; then
    local parent_rc=0
    ensure_safe_real_parent_dir "$base_dir" "$skills_dir" "0" || parent_rc=$?
    if [[ $parent_rc -ne 0 ]]; then
      if [[ $parent_rc -eq 1 && ! -L "$base_dir" && ! -e "$skills_dir" && ! -L "$skills_dir" ]]; then
        echo "  [skip]    $link_path (parent directory does not exist)"
      fi
      return "$parent_rc"
    fi

    if [[ ! -e "$link_path" && ! -L "$link_path" ]]; then
      echo "  [skip]    $link_path (not present)"
      return 0
    fi

    if [[ -L "$link_path" ]]; then
      local current_target
      if ! current_target="$(readlink "$link_path")"; then
        echo "  [error]   Failed to read symlink target for $link_path." >&2
        return 2
      fi
      if [[ "${current_target%/}" == "${target_path%/}" ]]; then
        if ! rm "$link_path"; then
          echo "  [error]   Failed to remove symlink $link_path." >&2
          return 2
        fi
        echo "  [removed] $link_path"
        return 0
      fi
    fi

    echo "  [warn]    Leaving $link_path untouched (it does not link to $target_path)." >&2
    return 1
  fi

  local parent_rc=0
  ensure_safe_real_parent_dir "$base_dir" "$skills_dir" "1" || parent_rc=$?
  if [[ $parent_rc -ne 0 ]]; then
    return "$parent_rc"
  fi

  if [[ -L "$link_path" ]]; then
    local current_target
    if ! current_target="$(readlink "$link_path")"; then
      echo "  [error]   Failed to read symlink target for $link_path." >&2
      return 2
    fi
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

  if ! ln -s "$target_path" "$link_path"; then
    echo "  [error]   Failed to create symlink $link_path -> $target_path." >&2
    return 2
  fi
  echo "  [linked]  $link_path -> $target_path"
  return 0
}

update_antigravity_manifest() {
  local home_dir="${HOME%/}"
  local gemini_dir="$home_dir/.gemini"
  local config_dir="$gemini_dir/config"
  local manifest="$config_dir/skills.json"

  local path_to_check
  for path_to_check in "$gemini_dir" "$config_dir" "$manifest"; do
    if [[ -L "$path_to_check" ]]; then
      local target
      target="$(readlink "$path_to_check" 2>/dev/null || true)"
      local target_detail=""
      if [[ -n "$target" ]]; then
        target_detail=" (target: $target)"
      fi
      if [[ $UNINSTALL -eq 1 ]]; then
        echo "  [warn]    Leaving $manifest untouched: $path_to_check is a symlink${target_detail}. Refusing to modify a redirected Antigravity configuration." >&2
      else
        echo "  [warn]    Skipping $manifest: $path_to_check is a symlink${target_detail}. Refusing to write through a redirected Antigravity configuration." >&2
      fi
      return 0
    fi
  done

  local mode="install"
  if [[ $UNINSTALL -eq 1 ]]; then
    mode="uninstall"
    if [[ ! -f "$manifest" ]]; then
      echo "  [skip]    $manifest (does not exist)"
      return
    fi
    if [[ ! -s "$manifest" ]]; then
      echo "  [skip]    $manifest (empty)"
      return
    fi
  else
    mkdir -p "$config_dir"

    if [[ ! -e "$manifest" ]]; then
      local tmp_file
      tmp_file="$(mktemp "$config_dir/.skills.json.tmp.XXXXXX")" || {
        echo "  [error]   Failed to create temporary Antigravity manifest in $config_dir." >&2
        return 1
      }
      local content
      content="$(printf '{\n  "entries": [\n    {\n      "path": "%s"\n    }\n  ]\n}\n' "$HUB_MANIFEST_PATH")"
      if ! ( printf '%s\n' "$content" > "$tmp_file" ); then
        rm -f "$tmp_file"
        echo "  [error]   Failed to write temporary Antigravity manifest $tmp_file." >&2
        return 1
      fi
      if [[ "$(cat "$tmp_file" 2>/dev/null; printf x)" != "${content}"$'\n'"x" ]]; then
        rm -f "$tmp_file"
        echo "  [error]   Failed to validate written Antigravity manifest $tmp_file." >&2
        return 1
      fi
      if ! mv "$tmp_file" "$manifest"; then
        rm -f "$tmp_file"
        echo "  [error]   Failed to replace Antigravity manifest $manifest." >&2
        return 1
      fi
      echo "  [created] $manifest (added \"$HUB_MANIFEST_PATH\")"
      return
    fi

    if [[ ! -s "$manifest" ]]; then
      echo "  [warn]    Skipping $manifest: file already exists and is empty. Refusing to overwrite." >&2
      return
    fi
  fi

  if command -v python3 >/dev/null 2>&1; then
    python3 - "$manifest" "$HUB_MANIFEST_PATH" "$mode" <<'PY'
import json, os, signal, stat, sys, tempfile

if hasattr(signal, "SIGXFSZ"):
    signal.signal(signal.SIGXFSZ, signal.SIG_IGN)

path, hub, mode = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    with open(path, "r", encoding="utf-8-sig") as f:
        data = json.load(f)
except Exception as e:
    if mode == "uninstall":
        print(f"  [warn]    Leaving {path} untouched (failed to parse JSON: {e})", file=sys.stderr)
    else:
        print(f"  [warn]    Skipping {path}: failed to parse existing JSON ({e}). Refusing to overwrite.", file=sys.stderr)
    sys.exit(0)

if not isinstance(data, dict):
    if mode == "uninstall":
        print(f"  [warn]    Leaving {path} untouched (expected a top-level JSON object).", file=sys.stderr)
    else:
        print(f"  [warn]    Skipping {path}: expected a top-level JSON object. Refusing to overwrite.", file=sys.stderr)
    sys.exit(0)

if mode == "uninstall":
    entries = data.get("entries")
    if not isinstance(entries, list):
        print(f"  [skip]    {path} (no entries)")
        sys.exit(0)
    remaining = [e for e in entries if not (isinstance(e, dict) and str(e.get("path", "")).rstrip("/") == hub)]
    if len(remaining) == len(entries):
        print(f'  [skip]    {path} does not list "{hub}"')
        sys.exit(0)
    data["entries"] = remaining
    done_msg = f'  [updated] {path} (removed "{hub}", kept {len(remaining)} other entry/entries)'
else:
    entries = data.setdefault("entries", [])
    if not isinstance(entries, list):
        print(f'  [warn]    Skipping {path}: "entries" is not an array. Refusing to overwrite.', file=sys.stderr)
        sys.exit(0)
    if any(isinstance(e, dict) and str(e.get("path", "")).rstrip("/") == hub for e in entries):
        print(f'  [ok]      {path} already includes "{hub}"')
        sys.exit(0)
    entries.append({"path": hub})
    done_msg = f'  [updated] {path} (added "{hub}")'

serialized = json.dumps(data, indent=2, ensure_ascii=False) + "\n"
checked = json.loads(serialized)
if not isinstance(checked, dict) or not isinstance(checked.get("entries"), list):
    print(f"  [error]   Refusing to write invalid serialized manifest for {path}.", file=sys.stderr)
    sys.exit(1)

tmp_path = None
try:
    orig_mode = stat.S_IMODE(os.stat(path).st_mode)
    fd, tmp_path = tempfile.mkstemp(prefix=".skills.json.tmp.", dir=os.path.dirname(path) or ".")
    try:
        f = os.fdopen(fd, "w", encoding="utf-8")
    except BaseException:
        os.close(fd)
        raise
    with f:
        f.write(serialized)
        f.flush()
        os.fsync(f.fileno())
    os.chmod(tmp_path, orig_mode)
    with open(tmp_path, "r", encoding="utf-8") as vf:
        verified = json.load(vf)
    if not isinstance(verified, dict) or not isinstance(verified.get("entries"), list):
        raise ValueError("written temporary manifest failed validation")
    os.replace(tmp_path, path)
    tmp_path = None
except Exception as e:
    print(f"  [error]   Failed to write {path}: {e}", file=sys.stderr)
    sys.exit(1)
finally:
    if tmp_path is not None:
        try:
            os.unlink(tmp_path)
        except OSError:
            pass

print(done_msg)
PY
  elif command -v node >/dev/null 2>&1; then
    node - "$manifest" "$HUB_MANIFEST_PATH" "$mode" <<'JS'
const crypto = require("crypto");
const fs = require("fs");
const path = require("path");

try { process.on("SIGXFSZ", () => {}); } catch {}

const [manifestPath, hub, mode] = process.argv.slice(2);
let data;
try {
  const raw = fs.readFileSync(manifestPath, "utf8").replace(/^\uFEFF/, "");
  data = JSON.parse(raw);
} catch (e) {
  if (mode === "uninstall") {
    console.error(`  [warn]    Leaving ${manifestPath} untouched (failed to parse JSON: ${e.message})`);
  } else {
    console.error(`  [warn]    Skipping ${manifestPath}: failed to parse existing JSON (${e.message}). Refusing to overwrite.`);
  }
  process.exit(0);
}

if (!data || typeof data !== "object" || Array.isArray(data)) {
  if (mode === "uninstall") {
    console.error(`  [warn]    Leaving ${manifestPath} untouched (expected a top-level JSON object).`);
  } else {
    console.error(`  [warn]    Skipping ${manifestPath}: expected a top-level JSON object. Refusing to overwrite.`);
  }
  process.exit(0);
}

let doneMsg;
if (mode === "uninstall") {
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
  doneMsg = `  [updated] ${manifestPath} (removed "${hub}", kept ${remaining.length} other entry/entries)`;
} else {
  if (data.entries === undefined) data.entries = [];
  if (!Array.isArray(data.entries)) {
    console.error(`  [warn]    Skipping ${manifestPath}: "entries" is not an array. Refusing to overwrite.`);
    process.exit(0);
  }
  const exists = data.entries.some(e => e && typeof e.path === "string" && e.path.replace(/\/+$/, "") === hub);
  if (exists) {
    console.log(`  [ok]      ${manifestPath} already includes "${hub}"`);
    process.exit(0);
  }
  data.entries.push({ path: hub });
  doneMsg = `  [updated] ${manifestPath} (added "${hub}")`;
}

const serialized = JSON.stringify(data, null, 2) + "\n";
const checked = JSON.parse(serialized);
if (!checked || typeof checked !== "object" || !Array.isArray(checked.entries)) {
  console.error(`  [error]   Refusing to write invalid serialized manifest for ${manifestPath}.`);
  process.exit(1);
}

let tmpPath = null;
let fd = null;
try {
  const origMode = fs.statSync(manifestPath).mode & 0o7777;
  const dir = path.dirname(manifestPath);
  for (let i = 0; i < 16; i++) {
    const candidate = path.join(dir, `.skills.json.tmp.${process.pid}.${crypto.randomBytes(6).toString("hex")}`);
    try {
      fd = fs.openSync(candidate, "wx", 0o600);
      tmpPath = candidate;
      break;
    } catch (err) {
      if (err && err.code === "EEXIST") continue;
      throw err;
    }
  }
  if (fd === null) throw new Error("could not create temporary file");
  const buf = Buffer.from(serialized, "utf8");
  let written = 0;
  while (written < buf.length) {
    written += fs.writeSync(fd, buf, written, buf.length - written);
  }
  fs.fsyncSync(fd);
  fs.closeSync(fd);
  fd = null;
  fs.chmodSync(tmpPath, origMode);
  const verified = JSON.parse(fs.readFileSync(tmpPath, "utf8"));
  if (!verified || typeof verified !== "object" || !Array.isArray(verified.entries)) {
    throw new Error("written temporary manifest failed validation");
  }
  fs.renameSync(tmpPath, manifestPath);
  tmpPath = null;
  console.log(doneMsg);
} catch (err) {
  console.error(`  [error]   Failed to write ${manifestPath}: ${err.message}`);
  process.exitCode = 1;
} finally {
  if (fd !== null) {
    try { fs.closeSync(fd); } catch {}
  }
  if (tmpPath !== null) {
    try { fs.unlinkSync(tmpPath); } catch {}
  }
}
JS
  else
    if [[ $UNINSTALL -eq 1 ]]; then
      echo "  [warn]    Neither python3 nor node is installed; remove \"$HUB_MANIFEST_PATH\" from $manifest manually." >&2
    else
      echo "  [warn]    $manifest already exists and neither python3 nor node is installed." >&2
      echo "            Add {\"path\": \"$HUB_MANIFEST_PATH\"} to its \"entries\" array manually." >&2
    fi
  fi
}

action="Linking"
[[ $UNINSTALL -eq 1 ]] && action="Unlinking"
echo "$action $STACK_NAME from $SCRIPT_DIR (strictly additive, never overwrites)..."

HAD_ERROR=0

echo ""
echo "[Universal / Codex] $HOME/.agents/skills/$STACK_NAME"
AGENTS_READY=0
AGENTS_FAILED=0
AGENTS_RC=0
set_additive_stack_link "$HOME/.agents" "$HOME/.agents/skills" "$REPO_SKILLS_ROOT" || AGENTS_RC=$?
if [[ $AGENTS_RC -eq 0 ]]; then
  AGENTS_READY=1
elif [[ $AGENTS_RC -eq 2 ]]; then
  AGENTS_FAILED=1
  HAD_ERROR=1
fi

if [[ $SKIP_CLAUDE -eq 0 ]]; then
  CLAUDE_ROOT="${CLAUDE_CONFIG_DIR_ARG:-${CLAUDE_CONFIG_DIR:-$HOME/.claude}}"
  CLAUDE_ROOT="$(strip_trailing_slashes "$CLAUDE_ROOT")"
  if [[ -n "$CLAUDE_CONFIG_DIR_ARG" || -d "$CLAUDE_ROOT" || -L "$CLAUDE_ROOT" ]]; then
    echo ""
    echo "[Claude Code] ${CLAUDE_ROOT%/}/skills/$STACK_NAME"
    CLAUDE_RC=0
    set_additive_stack_link "$CLAUDE_ROOT" "${CLAUDE_ROOT%/}/skills" "$SCRIPT_DIR" || CLAUDE_RC=$?
    if [[ $CLAUDE_RC -eq 2 ]]; then
      HAD_ERROR=1
    fi
  fi
fi

if [[ $SKIP_ANTIGRAVITY -eq 0 ]]; then
  echo ""
  echo "[Antigravity] $HOME/.gemini/config/skills.json"
  if [[ $UNINSTALL -eq 1 ]]; then
    if [[ $AGENTS_FAILED -eq 0 ]]; then
      update_antigravity_manifest
    else
      echo "  [warn]    Skipping $HOME/.gemini/config/skills.json because unlinking $HOME/.agents/skills/$STACK_NAME failed." >&2
    fi
  elif [[ $AGENTS_READY -eq 1 ]]; then
    update_antigravity_manifest
  elif [[ $AGENTS_FAILED -eq 1 ]]; then
    echo "  [warn]    Skipping $HOME/.gemini/config/skills.json because linking $HOME/.agents/skills/$STACK_NAME failed." >&2
  else
    echo "  [warn]    Skipping $HOME/.gemini/config/skills.json because $HOME/.agents/skills/$STACK_NAME was not linked." >&2
  fi
fi

echo ""
if [[ $HAD_ERROR -ne 0 ]]; then
  echo "Completed with errors. See [error] messages above." >&2
  exit 1
fi
echo "Done. Restart your agent session (or open a new thread in T3 Code) to pick up changes."
