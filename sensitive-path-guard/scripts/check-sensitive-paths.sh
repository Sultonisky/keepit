#!/usr/bin/env bash
# Block sensitive tracked paths and PPK/PEM names in the worktree and Git history.
# Copy into a target repo as scripts/check-sensitive-paths.sh and adapt regexes.
# Patterns are predictive across domains (not HR-only). Extend from AGENTS.md.
set -euo pipefail

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$root"

blocked_regexes=(
  # Env / backups / DB
  '(^|/)\.env($|\.)'
  '(^|/)bak/'
  '\.bak$'
  '\.(sql|dump|backup)$'

  # People / ops tabular dumps under tracked data trees
  '(^|/)data/.*\.(xlsx|xls|xlsm|ods|csv|tsv)$'
  '(^|/)(exports|imports|uploads)/.*\.(xlsx|xls|xlsm|ods|csv|tsv|zip)$'

  # Credential / key material filenames
  'service[-_]?account.*\.json$'
  'credentials\.json$'
  '(^|/).*credentials.*\.(json|ini|yml|yaml)$'
  '\.(p12|pfx)$'
  # SSH / VPS / deploy keys — private AND public stay out of git
  # (use GitHub Actions secrets / local SSH agent; never commit "just the .pub")
  '(^|/)\.ssh/'
  '(^|/)id_(rsa|ed25519|ecdsa|dsa)(|\.pub)$'
  '(^|/).*_(rsa|ed25519|ecdsa|dsa)(|\.pub)$'
  '(^|/)(deploy|vps|server|github|ci|actions?)[_-]?.*(key|ssh)(|\.pub)$'
  '(^|/).*ed25519.*\.(key|pub)$'
  '(^|/)\.kube/config$'
  'kubeconfig'
  '\.tfstate(|\.backup)$'

  # Private app storage (Laravel + generic)
  '(^|/).*storage/app/private/'
  '(^|/)(storage|var|\.data)/private/'
  '(^|/).*/(credentials|secrets)/'
  '(^|/)uploads/private/'

  # Ops / debug artifacts that often contain tokens or PII
  '(^|/)deploy[-_]?logs?/'
  '(^|/)ci-logs?/'
  '\.har$'
  'heapdump'
  '(^|/)core\.[0-9]+$'
)

allowed_regexes=(
  '(^|/)\.env\.example$'
  # '(^|/)data/reference_stub\.json$'
  # '(^|/)data/geo_regions\.(json|js)$'
  # '(^|/)tests/Fixtures/.*_(sample|invalid)\.(csv|json)$'
)

is_allowed() {
  local path="$1"
  local re
  for re in "${allowed_regexes[@]}"; do
    if [[ "$path" =~ $re ]]; then
      return 0
    fi
  done
  return 1
}

fail=0
while IFS= read -r path; do
  [[ -z "$path" ]] && continue
  if is_allowed "$path"; then
    continue
  fi
  for re in "${blocked_regexes[@]}"; do
    if [[ "$path" =~ $re ]]; then
      echo "BLOCKED tracked path: $path  (matched /$re/)"
      fail=1
      break
    fi
  done
done < <(git ls-files -z | tr '\0' '\n')

# PPK/PEM files are forbidden even when untracked or ignored. Inspect names
# only; never read key contents or print their paths.
local_key_file_count="$(
  find "$root" -name .git -prune -o \( -type f -o -type l \) \
    \( -iname '*.pem' -o -iname '*.ppk' \) -print |
    awk 'END { print NR + 0 }'
)"
if [[ "$local_key_file_count" -gt 0 ]]; then
  echo "BLOCKED local key-file paths: $local_key_file_count PPK/PEM file(s) found; paths withheld."
  fail=1
fi

# Check index paths too, including staged additions whose working files are gone.
index_key_file_count="$(
  git ls-files -z |
    tr '\0' '\n' |
    awk 'tolower($0) ~ /\.(pem|ppk)$/ { count++ } END { print count + 0 }'
)"
if [[ "$index_key_file_count" -gt 0 ]]; then
  echo "BLOCKED Git index key-file paths: $index_key_file_count PPK/PEM file(s) found; paths withheld."
  fail=1
fi

# Check names in reachable history without exposing file contents or paths.
if git rev-parse --verify HEAD >/dev/null 2>&1; then
  history_key_file_count="$(
    git log --all --format= --name-only --no-renames |
      awk 'tolower($0) ~ /\.(pem|ppk)$/ { count++ } END { print count + 0 }'
  )"
  if [[ "$history_key_file_count" -gt 0 ]]; then
    echo "BLOCKED Git history key-file paths: $history_key_file_count PPK/PEM occurrence(s) found; paths withheld."
    fail=1
  fi
fi

if [[ "$fail" -ne 0 ]]; then
  echo
  echo "Sensitive-path check failed. Keep PPK/PEM files outside the repo and other sensitive files out of git."
  echo "For PPK/PEM findings, do not inspect contents; remove them from the repo and follow incident policy for Git history."
  exit 1
fi

echo "Sensitive-path check passed."
