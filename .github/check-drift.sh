#!/usr/bin/env bash
# Commander drift check (v1.10.1, E-13): fails when a live version stamp
# differs from VERSION or a CRITICAL rule is missing from the CLAUDE.md template.
# Run from the repository root.
set -u
version="$(tr -d '[:space:]' < VERSION)"
fail=0

# 1. Live stamps (document headers/footers), never the history lines.
while IFS= read -r line; do
  case "$line" in
    *"$version"*) ;;
    *) echo "::error::stamp not $version -> $line"; fail=1 ;;
  esac
done < <(grep -rnE '^#+ (Version|Template version):? [0-9]|^## Verzija: [0-9]|^\*\*Version:\*\* [0-9]|^\*Commander v[0-9]|governed by \*\*Commander v[0-9]' --include='*.md' . | grep -v '^./README.md:.*Version History')

# 2. Every CRITICAL rule id is inlined in the template.
template=automation/PROJECT_CLAUDE_MD_TEMPLATE.md
for id in $(grep -hoE '^## [MECA]-[0-9]+\..*🔴' CONSTITUTION.md ENGINEERING_RULES.md ACA_COMMUNICATION_PROTOCOL.md ARCHITECTURE_PATTERNS.md | grep -oE '^## [MECA]-[0-9]+' | cut -c4-); do
  if ! grep -qE "\*\*${id} " "$template"; then
    echo "::error::CRITICAL rule $id is missing from $template"
    fail=1
  fi
done

if [ "$fail" -eq 0 ]; then echo "Drift check passed for $version."; fi
exit "$fail"
