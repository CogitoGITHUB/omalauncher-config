#!/bin/sh
# push EVERYTHING incl. ignored (excl. secrets/build targets): subnet + .config

clear
V_AHEAD=0; V_BEHIND=0; V_TRACKED_N=0; V_UNTRACKED_N=0; V_SKIPPED=0; V_UPSTREAM=""

show_repo() {
  label=$1
  dir=$2
  V_AHEAD=0; V_BEHIND=0; V_TRACKED_N=0; V_UNTRACKED_N=0; V_SKIPPED=0; V_UPSTREAM=""
  echo "== $label ($dir) =="
  if ! git -C "$dir" rev-parse --git-dir >/dev/null 2>&1; then
    echo "  not a git repo"
    echo
    return
  fi
  printf '  checking remote...'
  if timeout 15 git -C "$dir" fetch --quiet 2>/dev/null; then
    printf ' done\n'
  else
    printf ' fetch failed/timed out - using last known remote state\n'
  fi
  branch=$(git -C "$dir" symbolic-ref --short HEAD 2>/dev/null || echo detached)
  V_UPSTREAM=$(git -C "$dir" rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null || true)

  # Tracked changes only: plain `git status` scans subnet's huge
  # untracked trees and hangs for minutes. Untracked is listed separately.
  tracked=$(git -C "$dir" status --porcelain --untracked-files=no)
  [ -n "$tracked" ] && V_TRACKED_N=$(printf '%s\n' "$tracked" | wc -l)
  untracked=$(timeout 5 git -C "$dir" ls-files --others --exclude-standard 2>/dev/null)
  rc=$?
  [ "$rc" -eq 124 ] && V_SKIPPED=1
  [ -n "$untracked" ] && V_UNTRACKED_N=$(printf '%s\n' "$untracked" | wc -l)

  if [ -z "$V_UPSTREAM" ]; then
    verdict="NO UPSTREAM - branch $branch was never pushed"
  else
    counts=$(git -C "$dir" rev-list --left-right --count "HEAD...@{upstream}" 2>/dev/null || echo "0 0")
    V_AHEAD=$(echo "$counts" | awk '{print $1}')
    V_BEHIND=$(echo "$counts" | awk '{print $2}')
    if [ "$V_AHEAD" -gt 0 ] && [ "$V_BEHIND" -gt 0 ]; then
      verdict="DIVERGED from $V_UPSTREAM - $V_AHEAD ahead, $V_BEHIND behind: pull first"
    elif [ "$V_AHEAD" -gt 0 ]; then
      verdict="NEEDS PUSH - $V_AHEAD commit(s) ahead of $V_UPSTREAM"
    elif [ "$V_BEHIND" -gt 0 ]; then
      verdict="NEEDS PULL - $V_BEHIND commit(s) behind $V_UPSTREAM"
    else
      verdict="UP TO DATE with $V_UPSTREAM (committed code)"
    fi
  fi
  [ "$V_SKIPPED" -eq 1 ] && verdict="$verdict; untracked scan skipped (tree too large)"
  if [ "$V_TRACKED_N" -gt 0 ] || [ "$V_UNTRACKED_N" -gt 0 ]; then
    verdict="$verdict; $V_TRACKED_N tracked + $V_UNTRACKED_N untracked uncommitted - commit + push to publish"
  elif [ "$V_SKIPPED" -eq 0 ]; then
    verdict="$verdict; working tree clean"
  fi
  echo "  $verdict"
  echo "  last: $(git -C "$dir" log -1 --date=short --format='%h %ad %s' 2>/dev/null)"
  if [ "$V_TRACKED_N" -gt 0 ]; then
    echo "  uncommitted (tracked):"
    printf '%s\n' "$tracked" | head -n 15 | sed 's/^/    /'
    [ "$V_TRACKED_N" -gt 15 ] && echo "    ... and $((V_TRACKED_N - 15)) more"
  fi
  if [ "$V_UNTRACKED_N" -gt 0 ]; then
    echo "  untracked:"
    printf '%s\n' "$untracked" | head -n 10 | sed 's/^/    /'
    [ "$V_UNTRACKED_N" -gt 10 ] && echo "    ... and $((V_UNTRACKED_N - 10)) more"
  fi
  echo
}

push_everything() {
  label=$1; dir=$2
  msg="auto: commit all $(date +%F)"
  echo "== $label: add EVERYTHING + commit + pull + push =="
  echo "  staging all tracked + untracked + ignored (excl. secrets, target*/node_modules, sockets)..."
  git -C "$dir" add -A
  git -C "$dir" add -f -A -- . \
    ':(exclude)**/*secret*' ':(exclude)**/*token*' ':(exclude)**/*.key' ':(exclude)**/*.pem' \
    ':(exclude)**/hosts.yml' ':(exclude)**/cookie' \
    ':(exclude)**/target/**' ':(exclude)**/target-*/**' ':(exclude)**/node_modules/**' \
    ':(exclude)**/*.sock' ':(exclude)**/*.sock.*' ':(exclude)**/*.pid' \
    2>/dev/null || echo "  $label: force-add warning (some files skipped)"
  big_list=$(mktemp)
  git -C "$dir" diff --cached --name-only > "$big_list"
  big_found=0
  while IFS= read -r f; do
    [ -f "$dir/$f" ] || continue
    sz=$(stat -c %s "$dir/$f" 2>/dev/null || echo 0)
    if [ "$sz" -gt 94371840 ]; then
      echo "  TOO BIG for GitHub (>90MB): $f ($sz bytes)"
      big_found=1
    fi
  done < "$big_list"
  rm -f "$big_list"
  [ "$big_found" -eq 1 ] && { echo "  $label: ABORT - big file(s) above would break push (left staged)"; return; }
  if git -C "$dir" diff --cached --quiet; then
    echo "  $label: nothing to commit"
  else
    git -C "$dir" diff --cached --stat | tail -n 8 | sed 's/^/    /'
    git -C "$dir" commit -m "$msg" || { echo "  $label: COMMIT FAILED - skipping push"; return; }
  fi
  timeout 30 git -C "$dir" pull --ff-only
  rc=$?
  echo "  $label pull exit: $rc"
  [ "$rc" -ne 0 ] && { echo "  $label: PULL FAILED (diverged?) - skipping push"; return; }
  timeout 600 git -C "$dir" push
  echo "  $label push exit: $?"
}

show_repo "subnet" "/root/subnet"
show_repo ".config" "/root/.config"

push_everything "subnet" "/root/subnet"
echo
push_everything ".config" "/root/.config"

echo
echo "== after push =="
show_repo "subnet" "/root/subnet"
show_repo ".config" "/root/.config"

printf 'press enter to close...'
read -r _ 2>/dev/null || true
