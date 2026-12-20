#!/usr/bin/env bash
# scripts/author-tools.sh against a stand-in gh (E): the author's tools come only to an account
# GitHub lets into the private repository; nothing for anyone else, nothing outside owner/.
# The stand-in answers like `gh api … --jq …` would (already filtered); FAKE_GH_* steer it.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SCRIPT="$HERE/../../scripts/author-tools.sh"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
fail=0
ok()  { printf '  ✓ %s\n' "$*"; }
bad() { printf '  ✕ %s\n' "$*"; fail=1; }

mkdir -p "$W/bin" "$W/nogh"
for tool in sh dash bash mkdir mktemp dirname cp mv find wc date rm cat base64 head printf sed chmod; do
  p="$(command -v "$tool" 2>/dev/null)" && ln -sf "$p" "$W/nogh/$tool"
done
cat > "$W/bin/gh" <<'GH'
#!/usr/bin/env bash
# stand-in gh: FAKE_GH_LOGIN (empty: not logged in), FAKE_GH_ACCESS=1|0, FAKE_GH_EVIL=1 (a path out of owner/),
# FAKE_GH_DEBUG=0 (an older admin branch, without the game's debug panel owner/debug/)
[[ "$1" == api ]] || exit 1
case "$2" in
  user) [[ -n "${FAKE_GH_LOGIN:-}" ]] && echo "$FAKE_GH_LOGIN" && exit 0; echo "HTTP 401" >&2; exit 1 ;;
  repos/*/git/trees/*)
    [[ "${FAKE_GH_ACCESS:-0}" == 1 ]] || { echo "HTTP 404" >&2; exit 1; }
    echo "100755 sha-editor .config/quickshell/angelos/owner/novel-editor/nov-editor.py"
    echo "100644 sha-page .config/quickshell/angelos/owner/novel-editor/index.html"
    echo "100644 sha-list .config/quickshell/angelos/owner/publish.list"
    if [[ "${FAKE_GH_DEBUG:-1}" == 1 ]]; then
      echo "100644 sha-dbgcore .config/quickshell/angelos/owner/debug/GameDebugCore.qml"
      echo "100644 sha-dbgwin .config/quickshell/angelos/owner/debug/GameDebugWindow.qml"
    fi
    [[ "${FAKE_GH_EVIL:-0}" == 1 ]] && echo "100644 sha-evil .config/quickshell/angelos/owner/../../evil.sh"
    exit 0 ;;
  repos/*/git/blobs/*) printf 'content of %s\n' "${2##*/}" | base64 ;;
  repos/*) [[ "${FAKE_GH_ACCESS:-0}" == 1 ]] && { echo "x/y"; exit 0; }; echo "HTTP 404: Not Found" >&2; exit 1 ;;
  *) exit 1 ;;
esac
GH
chmod +x "$W/bin/gh"

run() {  # run CASE ARGS… — a fresh shell dir per case
  local c="$1"; shift
  mkdir -p "$W/$c/shell" "$W/$c/cfg"
  env ANGELOS_SHELL_DIR="$W/$c/shell" XDG_CONFIG_HOME="$W/$c/cfg" "$@"
}

# This distribution has no owner download, even with a logged-in gh.
set -e
for access in 0 1; do
  for action in fetch login --force; do
    if run isolated env PATH="$W/bin:$PATH" FAKE_GH_LOGIN=someone FAKE_GH_ACCESS="$access" sh "$SCRIPT" "$action" >"$W/out" 2>&1; then
      echo "Unexpected access for $action" >&2
      exit 1
    fi
    grep -Fq 'unavailable in Nocturne' "$W/out"
    [[ ! -e "$W/isolated/shell/owner" && ! -e "$W/isolated/cfg/angelos/owner" ]]
  done
  [[ $(run isolated env PATH="$W/bin:$PATH" FAKE_GH_ACCESS="$access" sh "$SCRIPT" status) == 'absent no-access -' ]]
done
echo "Nocturne owner downloads disabled"
