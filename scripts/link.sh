#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_SRC="${REPO_DIR}/skills"
AGENTS_DIR="${HOME}/.agents/skills"
CLAUDE_DIR="${HOME}/.claude/skills"

UNLINK=0
if [[ "${1:-}" == "--unlink" ]]; then
  UNLINK=1
fi

mkdir -p "${AGENTS_DIR}" "${CLAUDE_DIR}"

for skill_path in "${SKILLS_SRC}"/*; do
  [[ -d "${skill_path}" && -f "${skill_path}/SKILL.md" ]] || continue
  name="$(basename "${skill_path}")"
  agents_target="${AGENTS_DIR}/${name}"
  claude_target="${CLAUDE_DIR}/${name}"

  if [[ "${UNLINK}" -eq 1 ]]; then
    if [[ -L "${agents_target}" && "$(readlink "${agents_target}")" == "${skill_path}" ]]; then
      rm -f "${agents_target}"
      echo "unlinked ${agents_target}"
    fi
    if [[ -L "${claude_target}" && "$(readlink "${claude_target}")" == "../../.agents/skills/${name}" ]]; then
      rm -f "${claude_target}"
      echo "unlinked ${claude_target}"
    fi
    continue
  fi

  if [[ -e "${agents_target}" && ! -L "${agents_target}" ]]; then
    echo "ERROR: ${agents_target} exists and is not a symlink; refusing to overwrite." >&2
    exit 1
  fi
  ln -sfn "${skill_path}" "${agents_target}"
  echo "linked ${agents_target} -> ${skill_path}"

  if [[ -e "${claude_target}" && ! -L "${claude_target}" ]]; then
    echo "ERROR: ${claude_target} exists and is not a symlink; refusing to overwrite." >&2
    exit 1
  fi
  ln -sfn "../../.agents/skills/${name}" "${claude_target}"
  echo "linked ${claude_target} -> ../../.agents/skills/${name}"
done
