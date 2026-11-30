#!/usr/bin/env bash
# What's left for you after the Release workflow uploads a tag, on the run's summary page (and the log).
# CurseForge's API can't edit a project's description or its Images tab, so those stay manual; this says when
# they're needed. Usage (the workflow sets these): VERSION=0.0.2 TAG=v0.0.2 [CF_RELEASE_TYPE=beta] [CF_FILE_ID=n]
set -u
prev=$(git describe --tags --abbrev=0 --match 'v[0-9]*.[0-9]*.[0-9]*' --exclude '*-*' "$TAG^" 2>/dev/null || true)
since=${prev:-the first release}
changed() { [ -z "$prev" ] || ! git diff --quiet "$prev" "$TAG" -- "$@"; }
{
  echo "## ${ADDON_TITLE:-Down to One} $VERSION is uploaded"
  echo
  echo "CurseForge lists it as **${CF_RELEASE_TYPE:-release}**, file id **${CF_FILE_ID:-unknown}**, and shows it Under Review until it's approved."
  echo
  if changed README.md; then
    echo "- **The README changed since $since:** paste it into CurseForge (the project, Description, Markdown), then Save."
  else
    echo "- The description is the same as at $since: nothing to paste."
  fi
  if changed docs/screenshots; then
    echo "- **Screenshots changed since $since:** upload them on the project's Images tab."
  fi
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
