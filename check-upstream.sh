#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Track the latest public releases of TheSuperHackers/GeneralsGameCode,
# fbraz3/GeneralsX and olcayseygan/CnCGeneralsZH-Reforged, plus TSH issues
# #473 (64-bit) and #3022 (-mod layering) and Reforged issue #228.
#
# Usage:
#   ./check-upstream.sh
#
# Needs curl and jq on PATH. Makes six unauthenticated GitHub REST calls.
# Prints BASELINE (first run), NO CHANGES, or a field-by-field diff against
# the previous snapshot. Exits non-zero if a request fails or the API rate
# limit is hit.
#
# Snapshots are written as YYYY-MM-DD.json under weekly-checks/raw/, next
# to this script, and scratch files go under tmp/. Override either path:
#   ZH_RAW_DIR=/path/to/raw ZH_TMP_DIR=/path/to/tmp ./check-upstream.sh
#
# Dates use Australia/Perth. No tokens or credentials are used or required.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
RAW_DIR="${ZH_RAW_DIR:-$ROOT/weekly-checks/raw}"
TMP_DIR="${ZH_TMP_DIR:-$ROOT/tmp}"
TODAY="$(TZ=Australia/Perth date +%Y-%m-%d)"
OUT_FILE="$RAW_DIR/$TODAY.json"
API_VERSION="2022-11-28"
USER_AGENT="zh-engine-research-upstream-check"

TSH="TheSuperHackers/GeneralsGameCode"
GX="fbraz3/GeneralsX"
ZHR="olcayseygan/CnCGeneralsZH-Reforged"

die() {
  printf '%s\n' "$1"
  exit 1
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "$1 is required"
}

need_cmd curl
need_cmd jq

mkdir -p "$RAW_DIR" "$TMP_DIR"
WORKDIR="$(mktemp -d "$TMP_DIR/check-XXXXXX")"
trap 'rm -rf "$WORKDIR"' EXIT

LAST_REMAINING=""

api_get() {
  local dest="$1" url="$2"
  local hdr="$dest.hdr" err="$dest.err" code remaining

  if [[ -n "$LAST_REMAINING" && "$LAST_REMAINING" == "0" ]]; then
    die "GitHub API rate limited (HTTP 200, remaining 0)"
  fi

  if ! code="$(curl -sS -D "$hdr" -o "$dest" -w '%{http_code}' \
      -H "Accept: application/vnd.github+json" \
      -H "X-GitHub-Api-Version: $API_VERSION" \
      -H "User-Agent: $USER_AGENT" \
      --max-time 45 \
      "$url" 2>"$err")"; then
    die "GitHub request failed: $(tr '\n' ' ' < "$err" | sed 's/[[:space:]]*$//')"
  fi

  remaining="$(awk 'tolower($1)=="x-ratelimit-remaining:" {print $2}' "$hdr" | tr -d '\r')"
  LAST_REMAINING="$remaining"

  if [[ "$code" == "403" || "$code" == "429" ]]; then
    die "GitHub API rate limited (HTTP $code, remaining ${remaining:-unknown})"
  fi
  if [[ "$code" != "200" ]]; then
    die "GitHub request failed: HTTP $code for $url"
  fi
  if [[ -n "$remaining" && "$remaining" == "0" ]]; then
    # Successful body kept; the next api_get will abort if another call is needed.
    :
  fi
}

extract_release() {
  local src="$1" dest="$2" repo="$3"
  jq -e --arg repo "$repo" '
    [.[ ] | select(.draft != true)]
    | if length == 0 or (.[0].tag_name | not) then
        error("no published release for " + $repo)
      else
        .[0] | {tag_name, published_at, html_url}
      end
  ' "$src" > "$dest" 2>"$dest.err" || die "GitHub response missing a published release for $repo"
}

extract_issue() {
  local src="$1" dest="$2" label="$3" fields="$4"
  jq -e --arg label "$label" --arg fields "$fields" '
    if ((.number | not) and (.title | not) and (.state | not)) then
      error("missing issue " + $label)
    else
      . as $i
      | ($fields | split(" "))
      | map({key: ., value: $i[.]})
      | from_entries
    end
  ' "$src" > "$dest" 2>"$dest.err" || die "GitHub request failed: could not read $label"
}

api_get "$WORKDIR/tsh-rel.json" "https://api.github.com/repos/$TSH/releases?per_page=1"
api_get "$WORKDIR/gx-rel.json" "https://api.github.com/repos/$GX/releases?per_page=1"
api_get "$WORKDIR/zhr-rel.json" "https://api.github.com/repos/$ZHR/releases?per_page=1"
api_get "$WORKDIR/tsh-473.json" "https://api.github.com/repos/$TSH/issues/473"
api_get "$WORKDIR/tsh-3022.json" "https://api.github.com/repos/$TSH/issues/3022"
api_get "$WORKDIR/zhr-228.json" "https://api.github.com/repos/$ZHR/issues/228"

extract_release "$WORKDIR/tsh-rel.json" "$WORKDIR/tsh-rel.slim.json" "$TSH"
extract_release "$WORKDIR/gx-rel.json" "$WORKDIR/gx-rel.slim.json" "$GX"
extract_release "$WORKDIR/zhr-rel.json" "$WORKDIR/zhr-rel.slim.json" "$ZHR"
extract_issue "$WORKDIR/tsh-473.json" "$WORKDIR/tsh-473.slim.json" "$TSH#473" \
  "state state_reason updated_at comments title"
extract_issue "$WORKDIR/tsh-3022.json" "$WORKDIR/tsh-3022.slim.json" "$TSH#3022" \
  "state state_reason updated_at comments title"
extract_issue "$WORKDIR/zhr-228.json" "$WORKDIR/zhr-228.slim.json" "$ZHR#228" \
  "state state_reason updated_at"

jq -n --sort-keys \
  --slurpfile tsh_release "$WORKDIR/tsh-rel.slim.json" \
  --slurpfile generalsx_release "$WORKDIR/gx-rel.slim.json" \
  --slurpfile reforged_release "$WORKDIR/zhr-rel.slim.json" \
  --slurpfile tsh_issue_473 "$WORKDIR/tsh-473.slim.json" \
  --slurpfile tsh_issue_3022 "$WORKDIR/tsh-3022.slim.json" \
  --slurpfile reforged_issue_228 "$WORKDIR/zhr-228.slim.json" \
  '{
    generalsx_release: $generalsx_release[0],
    reforged_issue_228: $reforged_issue_228[0],
    reforged_release: $reforged_release[0],
    tsh_issue_3022: $tsh_issue_3022[0],
    tsh_issue_473: $tsh_issue_473[0],
    tsh_release: $tsh_release[0]
  }' > "$WORKDIR/combined.json"

PREV=""
for f in "$RAW_DIR"/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].json; do
  [[ -e "$f" ]] || continue
  [[ "$(basename "$f" .json)" == "$TODAY" ]] && continue
  PREV="$f"
done

if [[ -z "$PREV" ]]; then
  jq -r '
    "BASELINE",
    "tsh_release: \(.tsh_release.tag_name) (\(.tsh_release.published_at))",
    "generalsx_release: \(.generalsx_release.tag_name) (\(.generalsx_release.published_at))",
    "reforged_release: \(.reforged_release.tag_name) (\(.reforged_release.published_at))",
    "tsh_issue_473: \(.tsh_issue_473.state), updated \(.tsh_issue_473.updated_at)",
    "tsh_issue_3022: \(.tsh_issue_3022.state), updated \(.tsh_issue_3022.updated_at)",
    "reforged_issue_228: \(.reforged_issue_228.state)"
      + (if .reforged_issue_228.state_reason == null then "" else " (\(.reforged_issue_228.state_reason))" end)
      + ", updated \(.reforged_issue_228.updated_at)"
  ' "$WORKDIR/combined.json"
else
  jq -n -r --slurpfile old "$PREV" --slurpfile new "$WORKDIR/combined.json" '
    def flatten:
      . as $o
      | reduce paths(scalars) as $p ({}; .[($p | join("."))] = ($o | getpath($p)));
    def show($o; $k):
      if ($o | has($k)) then ($o[$k] | tojson) else "(missing)" end;
    ($old[0] | flatten) as $a
    | ($new[0] | flatten) as $b
    | (($a | keys) + ($b | keys) | unique)
    | map(
        . as $k
        | select((($a | has($k)) and ($b | has($k)) and ($a[$k] == $b[$k])) | not)
        | "\($k): \(show($a; $k)) -> \(show($b; $k))"
      )
    | if length == 0 then "NO CHANGES" else .[] end
  '
fi

mv -f "$WORKDIR/combined.json" "$OUT_FILE"
