#!/bin/sh
# Starts one shadow pass on GitHub by calling the workflow_dispatch API.
# GitHub's own scheduler started fewer and fewer of the shadow slots (about 25 of
# 28 a week in October, 14 in November, 4 in the first days of December), while
# a manual dispatch starts at once. So the server's clock decides when, and
# GitHub only runs the pass. The workflow's concurrency group queues a pass
# that overlaps one GitHub started itself.
# The token comes from systemd (LoadCredential) and never appears on a command
# line: curl reads the header from its config on stdin.
set -eu

# The record ends on 2026-12-31 10:30 Taipei (02:30 UTC); stop dispatching after that.
if [ "$(date -u +%s)" -ge "$(date -u -d '2026-12-31 02:30' +%s)" ]; then
  echo "record ended on 2026-12-31: nothing to dispatch"
  exit 0
fi

token=$(tr -d '\r\n' < "$CREDENTIALS_DIRECTORY/github_token")
code=$(printf 'header = "Authorization: Bearer %s"\n' "$token" | curl -K - -sS -m 30 -o /dev/null -w '%{http_code}' \
  -X POST \
  -H 'Accept: application/vnd.github+json' \
  -H 'X-GitHub-Api-Version: 2022-11-28' \
  --data '{"ref":"main"}' \
  https://api.github.com/repos/yodablocks/leanvault/actions/workflows/shadow.yml/dispatches)
if [ "$code" = 204 ]; then
  echo "dispatched shadow.yml"
else
  echo "dispatch failed: HTTP $code"
  exit 1
fi
