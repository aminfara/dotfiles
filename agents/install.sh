#!/usr/bin/env bash
# Install the global agent instructions and the dotfiles-owned skills, laid out like Omarchy:
#   ~/.agents/AGENTS.md  -> dotfiles    ~/.claude/CLAUDE.md  -> ~/.agents/AGENTS.md
#   ~/.agents/skills/x   -> dotfiles    ~/.claude/skills/x   -> ~/.agents/skills/x
# Idempotent. Backs up a real AGENTS.md or CLAUDE.md once, as .bak; otherwise refuses to replace a real file or directory.
set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
agents="${AGENTS_HOME:-$HOME/.agents}"
claude="${CLAUDE_HOME:-$HOME/.claude}"
skills=(programming skill-linter writing-studio)

link() {
  local target="$1" name="$2"
  if [[ -e "$name" && ! -L "$name" ]]; then
    echo "skip: $name exists and is not a symlink" >&2
    return 1
  fi
  ln -sfn "$target" "$name"
  echo "linked: $name -> $target"
}

# Move a real file aside before linking over it. Never overwrites an earlier backup.
backup() {
  local name="$1"
  if [[ -f "$name" && ! -L "$name" && ! -e "$name.bak" && ! -L "$name.bak" ]]; then
    mv "$name" "$name.bak"
    echo "backed up: $name -> $name.bak"
  fi
}

mkdir -p "$agents/skills" "$claude/skills"
status=0

backup "$agents/AGENTS.md"
# Link into ~/.claude only once the ~/.agents side is ours.
if link "$src/global-agents.md" "$agents/AGENTS.md"; then
  backup "$claude/CLAUDE.md"
  link "$agents/AGENTS.md" "$claude/CLAUDE.md" || status=1
else
  status=1
fi
for skill in "${skills[@]}"; do
  if link "$src/skills/$skill" "$agents/skills/$skill"; then
    link "$agents/skills/$skill" "$claude/skills/$skill" || status=1
  else
    status=1
  fi
done
exit "$status"
