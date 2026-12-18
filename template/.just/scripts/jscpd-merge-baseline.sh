#!/usr/bin/env bash
# .just/scripts/jscpd-merge-baseline.sh BASE OURS THEIRS: the `jscpd` merge
# driver (see .gitattributes). A lane that accepts a clone and a lane that
# accepts another both add a key to the same `fingerprints` object, so git
# alone conflicts on the second land. Upstream jscpd 5.4.3 dropped
# `--merge-baseline`, so this script unions the three baselines itself:
# for every fingerprint key, a side unchanged from BASE keeps the other side's
# count, two sides that both moved keep the larger count, and a key neither
# side keeps is dropped. `head` and `scan` survive only when both sides agree.
#
# A missing or empty BASE is the empty baseline. Prefer jq already on PATH:
# `just land` and the project's dev shell both provide it. Fall back to the
# dev shell through direnv for a merge started outside it; if neither works
# (or any input is not a JSON baseline object), exit non-zero with OURS
# untouched so git reports the failed driver instead of leaving a half-merged
# baseline.
set -eo pipefail

[ "$#" -eq 3 ] || {
    echo "usage: jscpd-merge-baseline.sh BASE OURS THEIRS" >&2
    exit 2
}
base=$1
ours=$2
theirs=$3
[ -e "$base" ] || base=/dev/null
tmp=$(mktemp "${ours}.XXXXXX")
trap 'rm -f "$tmp"' EXIT

filter='
    def load($xs; $name):
      if ($xs | length) == 0 then {version: 1, fingerprints: {}}
      elif ($xs[0] | type) == "object" then $xs[0]
      else error("jscpd-merge-baseline: " + $name + " is not a JSON object")
      end;
    def counts($x; $name):
      ($x.fingerprints // {}) |
      if type == "object" then . else error("jscpd-merge-baseline: " + $name + ".fingerprints is not an object") end;
    def merged($was; $mine; $other):
      if $mine == $was then $other
      elif $other == $was then $mine
      elif $mine > $other then $mine
      else $other
      end;
    load($base; "BASE") as $b |
    load($ours; "OURS") as $o |
    load($theirs; "THEIRS") as $t |
    counts($b; "BASE") as $bf |
    counts($o; "OURS") as $of |
    counts($t; "THEIRS") as $tf |
    [ (($bf | keys) + ($of | keys) + ($tf | keys)) | unique[] ] as $keys |
    ([ $keys[] as $k
       | merged($bf[$k] // 0; $of[$k] // 0; $tf[$k] // 0) as $v
       | select($v > 0)
       | {key: $k, value: $v}
     ] | from_entries) as $fingerprints |
    {version: 1}
    + (if ($o.head == $t.head and $o.head != null) then {head: $o.head} else {} end)
    + (if ($o.scan == $t.scan and $o.scan != null) then {scan: $o.scan} else {} end)
    + {fingerprints: $fingerprints}
'

if command -v jq >/dev/null 2>&1; then
    jq -n --slurpfile base "$base" --slurpfile ours "$ours" --slurpfile theirs "$theirs" "$filter" >"$tmp"
else
    direnv exec . jq -n --slurpfile base "$base" --slurpfile ours "$ours" --slurpfile theirs "$theirs" "$filter" >"$tmp"
fi

chmod 644 "$tmp"
mv -f "$tmp" "$ours"
trap - EXIT
