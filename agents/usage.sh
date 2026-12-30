#!/bin/bash

hold=95
last_resort=90
reserve=70

rg -I -g '*.jsonl' '"type":"token_count".*"limit_id":"codex"' "${USAGE_CODEX_DIR:-$HOME/.codex/sessions}" 2>/dev/null |
jq -Rnr --argjson now "${USAGE_NOW:-$(date +%s)}" \
  --argjson hold "$hold" --argjson last "$last_resort" --argjson reserve "$reserve" \
  --arg cache "$(cat "${USAGE_CLAUDE_FILE:-$HOME/.cache/claude-usage.json}" 2>/dev/null)" '
  def stamp: strflocaltime("%d-%m %H:%M");
  def window:
    if type != "object" or (.resets_at | type) != "number" then null
    elif .resets_at <= $now then {used: 0}
    else (.used_percentage // .used_percent) as $used
      | if ($used | type) == "number" then {used: $used, reset: (.resets_at | stamp)} else null end
    end;
  def pool($short; $week):
    {short: ($short | window), week: ($week | window)}
    | .figure = ([.short.used, .week.used] | max)
    | .last = (.week.used >= $last);
  def show($label):
    select(.) | "\($label) \(.used | round)% (\(if .reset then "resets " + .reset else "reset" end))";
  def segment($name; read_time):
    $name + " " + (if .figure == null then "unknown"
      else [(.short | show("5h")), (.week | show("week")),
            (read_time | numbers | "read \(stamp)")] | join(", ")
      end);

  (($cache | fromjson? | objects) // {}) as $cache
  | pool($cache.five_hour; $cache.seven_day) as $claude
  | (reduce (inputs | fromjson? | select(.payload.rate_limits.limit_id == "codex")) as $r
      (null; if $r.timestamp > .timestamp then $r else . end)) as $record
  | ($record.payload.rate_limits | INDEX((.primary, .secondary) | objects; .window_minutes)) as $limits
  | pool($limits["300"]; $limits["10080"]) as $codex
  | ($claude.short.used >= $hold) as $held
  | (if $claude.last and $codex.last then "none"
     elif $held or $claude.last then "codex"
     elif $codex.last then "claude"
     elif $claude.figure == null or $codex.figure == null then "unknown"
     elif $claude.figure > $reserve then "codex"
     elif $claude.figure < $codex.figure then "claude"
     else "codex" end) as $verdict
  | [($claude | segment("claude"; $cache.written_at | select(. < $now - 600))),
     ($codex | segment("codex"; $record.timestamp | sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601)),
     (if $held then "claude: hold until \($claude.short.reset)" else empty end),
     (if $claude.last then "claude: last resort" else empty end),
     (if $codex.last then "codex: last resort" else empty end),
     "verdict: \($verdict)"] | join(" | ")
'
