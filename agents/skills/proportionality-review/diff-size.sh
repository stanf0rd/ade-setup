#!/usr/bin/env bash
# Usage: diff-size.sh <base> [head] — lines of <base>...<head> split into production (by area), tests and excluded.
set -euo pipefail

git diff -M --numstat "$1...${2:-HEAD}" | awk -F'\t' '
function newpath(p) {
  if (p !~ / => /) return p
  if (p !~ /\{/) { sub(/.* => /, "", p); return p }
  sub(/\{[^}]* => /, "", p); sub(/\}/, "", p); gsub(/\/\/+/, "/", p); return p
}
{
  p = newpath($3); a = $1 == "-" ? 0 : $1; d = $2 == "-" ? 0 : $2
  if ($1 == "-" || p ~ /^pnpm-lock\.yaml$|\.snap$|__snapshots__\/|^messages\/|\.md$|\.(svg|png|jpe?g|gif|webp|avif|woff2?|ttf|otf)$/) {
    k = "excluded"
  } else if (p ~ /\.(spec|test)\.(ts|svelte)$|\.play\.ts$|\.stories\.(ts|svelte)$|^setup-test\.ts$|^src\/storybook\/|^\.storybook\/|(^|\/)(__mocks__|__tests?__|tests?|test-utils|mocks?|mock-data|__stories__|stories|fixtures?)\/|(^|\/)(__mocks__|mocks)\.ts$|(^|\/)[^\/]*([Mm]ock|Harness|Story|[Ff]ixture|\.story[.-])[^\/]*$/) {
    k = "tests"
  } else {
    k = "production"
    n = split(p, s, "/"); area = s[1]
    for (i = 2; i < n && i <= 3; i++) area = area "/" s[i]
    aa[area] += a; ad[area] += d
  }
  add[k] += a; del[k] += d; files[k]++
  rows[k] = rows[k] sprintf("%7d %7d  %s\n", a, d, p)
}
END {
  printf "%-48s %7s %7s %7s\n", "production by area", "added", "deleted", "net"
  for (x in aa) printf "%-48s %7d %7d %7d\n", x, aa[x], ad[x], aa[x] - ad[x] | "sort -k2,2nr"
  close("sort -k2,2nr")
  print ""
  split("production tests excluded", ks, " ")
  for (i = 1; i <= 3; i++) printf "%-11s added %6d  deleted %6d  net %6d  files %4d\n", ks[i], add[ks[i]], del[ks[i]], add[ks[i]] - del[ks[i]], files[ks[i]]
  for (i = 1; i <= 3; i++) {
    if (rows[ks[i]] == "") continue
    printf "\n%s files (added deleted path):\n", ks[i]
    printf "%s", rows[ks[i]] | "sort -rn"
    close("sort -rn")
  }
}'
