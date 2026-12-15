#!/bin/bash
# Reproduces known bugs using a temporary home and a stub `claude`.
# Run `npm install` first. RED = bug present, green = fixed. Needs zsh.
# REPO=<path> tests another checkout.
REPO="${REPO:-$(cd "$(dirname "$0")/../.." && pwd)}"
[ -d "$REPO/node_modules/@inquirer" ] || { echo "Run npm install in $REPO first." >&2; exit 2; }
T="$(mktemp -d)" || exit 2
trap 'rm -rf "$T"' EXIT
export HOME="$T" SHELL=/bin/zsh REPO
unset CLAUDE_CONFIG_DIR

mkdir -p "$T/bin"
printf '#!/bin/bash\necho "STUB dir=$CLAUDE_CONFIG_DIR args=[$*]"\n' > "$T/bin/claude"
printf '#!/bin/bash\n[ -n "$CCA_FAIL" ] && [ "$1" = use ] && exit 1\nexec node "$REPO/bin/_cca.js" "$@"\n' > "$T/bin/_cca"
chmod +x "$T/bin/"*
export PATH="$T/bin:$PATH"

red=0
check() { if eval "$2"; then echo "RED    $1"; red=$((red+1)); else echo "green  $1"; fi; }
clone() { node -e 'require(process.env.REPO+"/lib/add").cloneConfig(process.env.HOME+"/.claude",process.argv[1])' "$1" 2>/dev/null; }
reset() {
  printf 'work=%s\npersonal=%s\nspace=%s\ngone=%s\nmcp=%s\n' "$T/.claude-work" "$T/.claude-personal" "$T/my dir/c" "$T/.claude-gone" "$T/.claude-work" > "$T/.claude-accounts.conf"
  echo work > "$T/.claude-active-account"
}
run() { zsh -fc "source '$T/block.sh'; $1" 2>&1; }

mkdir -p "$T/.claude/projects/-app/memory" "$T/.claude/backups" "$T/.claude-work" "$T/.claude-personal" "$T/my dir/c"
echo chat > "$T/.claude/projects/-app/abc.jsonl"
echo note > "$T/.claude/projects/-app/memory/MEMORY.md"
echo fake > "$T/.claude/.credentials.json"
echo fake > "$T/.claude/backups/.claude.json.backup.1"
echo "$T/bin/claude" > "$T/.claude-real-bin"
node "$REPO/bin/_cca.js" --shell-block > "$T/block.sh"

N="$T/.claude-new"; clone "$N"
check "#4  clone copies .credentials.json"         '[ -e "$N/.credentials.json" ]'
check "#4  clone copies .claude.json backups"      '[ -e "$N/backups/.claude.json.backup.1" ]'
check "#5  fresh clone copies transcripts"         '[ -e "$N/projects/-app/abc.jsonl" ]'
check "#5  fresh clone copies project memory"      '[ -e "$N/projects/-app/memory/MEMORY.md" ]'

reset; out="$(CCA_FAIL=1 run 'claude personal')"
check "#7  failed switch opens previous account"   '[[ "$out" == *"STUB dir=$T/.claude-work "* ]]'
reset; run 'claude personal' >/dev/null
check "#8  launch changes the default account"     '[ "$(cat "$T/.claude-active-account")" = personal ]'
reset; out="$(run 'claude gone')"
check "#10 missing directory is launched"          '[[ "$out" == *"STUB dir="* ]]'
reset; out="$(run 'claude space')"
check "#11 spaces removed from path"               '[[ "$out" == *"/mydir/c "* ]]'
reset; out="$(run 'claude "w..k"')"
check "#12 pattern-like prompt is dropped"         '[[ "$out" != *"args=[w..k]"* ]]'
reset; out="$(run 'claude mcp list')"
check "#13 account name hijacks claude mcp"        '[[ "$out" == *"args=[list]"* ]]'

ln -s /nonexistent "$T/.claude/broken"
check "#14 broken symlink crashes clone"           '! clone "$T/.claude-new2"'
printf '#[off] # >>> claud-code-account-switcher >>>\n' > "$T/.zshrc"
out="$(node -e 'console.log(require(process.env.REPO+"/lib/shell").patchShellProfile(process.env.HOME+"/.zshrc"))')"
check "#19 commented-out block counts as installed" '[[ "$out" == *false* ]]'

echo; echo "$red bug(s) present"
[ "$red" -eq 0 ]
