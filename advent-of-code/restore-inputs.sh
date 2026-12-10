#!/usr/bin/env bash
set +x
set -euo pipefail
shopt -s nullglob
umask 077
mode=curl
if (( $# == 1 )) && [[ $1 == --ardia ]]; then
  mode=ardia
elif (( $# != 0 )); then
  echo "Usage: $0 [--ardia]" >&2
  exit 1
fi

# Keep the cookie out of child processes' arguments and environments.
cookie=${AOC_SESSION-}
export -n cookie
unset AOC_SESSION
cd -- "$(dirname -- "$0")"
browser_session=
tab=
temp=
started=false
restored=0
skipped=0

cleanup() {
  if [[ -n $temp ]]; then rm -f -- "$temp"; fi
  if [[ -n $tab ]]; then
    ardia tabs close "$tab" >/dev/null || true
  fi
  if [[ -n $browser_session ]]; then
    ardia browse --session "$browser_session" close >/dev/null || true
  fi
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

start_curl() {
  if ! command -v curl >/dev/null; then
    echo "Install curl to download Advent of Code inputs." >&2
    return 1
  fi
  if [[ -z $cookie && -t 0 ]]; then
    printf 'Paste your Advent of Code session cookie (hidden): ' >&2
    IFS= read -rs cookie || cookie=
    printf '\n' >&2
  fi
  if [[ -z $cookie ]]; then
    echo "Set AOC_SESSION to your adventofcode.com session cookie and rerun." >&2
    return 1
  fi
  case $cookie in
    *$'\r'*|*$'\n'*|*';'*) echo "Invalid Advent of Code session cookie." >&2; return 1 ;;
  esac
}

start_ardia() {
  if ! command -v ardia >/dev/null || ! command -v jq >/dev/null; then
    echo "Install the Ardia CLI and jq to use --ardia." >&2
    return 1
  fi
  local profile
  profile=$(ardia call profiles.list --json |
    jq -er 'map(select(.name == "personal")) | if length == 1 then .[0].id else error("Expected one personal Ardia profile") end')
  tab=$(ardia tabs open --profile "$profile" --json https://adventofcode.com/ |
    jq -er '.results[0].tabs[0]')
  ardia tabs wake "$tab" >/dev/null
  ardia call tabs.waitSettled -p "tab=$tab" -p frame:=false -p idle:=false --json |
    jq -e 'if .settled then true else error("The Advent of Code tab did not finish loading") end' >/dev/null
  browser_session="aoc-inputs-$tab"
  ardia browse --session "$browser_session" tab "$tab" >/dev/null
}

download_curl() {
  local response
  response=$(printf 'Cookie: session=%s\n' "$cookie" |
    curl -q --silent --show-error --fail --connect-timeout 10 --max-time 45 \
      --retry 2 --retry-delay 3 --user-agent 'github.com/afonsojramos/competitive-programming input restore' \
      --header @- --output "$temp" --write-out '%{http_code} %{content_type}' "$1") || return 1
  [[ $response == '200 text/plain' || $response == '200 text/plain;'* ]]
}

download_ardia() {
  ardia browse --session "$browser_session" --pin-tab --full --json eval --isolated \
    "fetch('$1', {mode: 'same-origin', redirect: 'error', signal: AbortSignal.timeout(45000)})
      .then(r => r.status === 200 && r.headers.get('content-type')?.split(';')[0] === 'text/plain'
        ? r.text() : null)" |
    jq -erj 'select(.success) | .data.result | strings' > "$temp"
}

for year in [0-9][0-9][0-9][0-9]; do
  for source in "$year"/src/day[0-9][0-9].{gleam,go,rs,swift,ts}; do
    name=${source##*/}
    day=${name#day}
    day=${day%%.*}
    dest="$year/inputs/day$day.txt"
    if [[ -f $dest ]]; then
      skipped=$((skipped + 1))
      continue
    fi
    if [[ -e $dest || -L $dest ]]; then
      echo "Expected a regular file at $dest." >&2
      exit 1
    fi

    if "$started"; then
      sleep 3
    else
      "start_$mode"
      started=true
    fi
    mkdir -p -- "$year/inputs"
    temp=$(mktemp "$year/inputs/.day$day.XXXXXX")
    if ! "download_$mode" "https://adventofcode.com/$year/day/${day#0}/input" || [[ ! -s $temp ]]; then
      echo "Could not download $year Day $day. Check your Advent of Code login and rerun." >&2
      exit 1
    fi
    # Publish only a complete file, without replacing an input another run created.
    if ln "$temp" "$dest"; then
      echo "Restored $dest"
      restored=$((restored + 1))
    elif [[ -f $dest ]]; then
      skipped=$((skipped + 1))
    else
      exit 1
    fi
    rm -f -- "$temp"
    temp=
  done
done
echo "Restored: $restored. Already present: $skipped."
