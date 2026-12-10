#!/usr/bin/env bash
# Bring AgenDAV in this repo to the latest upstream release, in place.
#
# Called by the upstream-watch workflow (visibilityspots/github-workflows) from
# the repo root. Edits Dockerfile and goss.yaml, prints the AgenDAV version on
# stdout and nothing else. Exits non-zero when an edit did not land, so a
# changed file layout breaks the run instead of opening an empty PR.
#
#   .github/upstream-bump.sh            latest release
#   .github/upstream-bump.sh 0.13.0     a given release (workflow test runs)
#   .github/upstream-bump.sh --current  print the version in the repo, change nothing
#                                        (upstream-tag.yml names the tag after it)
#
# The Alpine base image is not touched here: Dependabot bumps the FROM lines.
#
# The SHA256 is computed from the same download this script fetches: it pins
# the build to what was reviewed, it does not prove the upstream tarball is genuine.
# The merge of the PR is the gate.
set -euo pipefail

gh_api() { curl -fsSL -H 'Accept: application/vnd.github+json' ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "https://api.github.com/$1"; }

cur_version=$(sed -n 's/^ARG VERSION=//p' Dockerfile | head -n 1)
[ -n "$cur_version" ] || { echo "cannot read ARG VERSION from Dockerfile" >&2; exit 2; }
[ "${1:-}" = --current ] && { echo "$cur_version"; exit 0; }

if [ -n "${1:-}" ]; then
  version=$1
else
  # latest published release (not a pre-release, not a draft)
  version=$(gh_api repos/agendav/agendav/releases/latest | jq -r .tag_name)
  # never step back: "latest" can be a patch on an older series
  [ "$(printf '%s\n%s\n' "$cur_version" "$version" | sort -V | tail -n 1)" = "$version" ] || version=$cur_version
fi
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "unexpected AgenDAV version: $version" >&2; exit 2; }

if [ "$version" != "$cur_version" ]; then
  tmp=$(mktemp)
  trap 'rm -f "$tmp"' EXIT
  # the release can be published before its tarball is attached
  curl -fsSL --retry 10 --retry-delay 30 --retry-all-errors -o "$tmp" "https://github.com/agendav/agendav/releases/download/${version}/agendav-${version}.tar.gz"
  sha=$(sha256sum "$tmp" | cut -d' ' -f1)
  sed -i -e "s/^ARG VERSION=.*/ARG VERSION=${version}/" -e "s/^ARG SHA256=.*/ARG SHA256=${sha}/" Dockerfile
  sed -i "s/const V = '[^']*';/const V = '${version}';/" goss.yaml
  grep -q "^ARG SHA256=${sha}$" Dockerfile || { echo "SHA256 not written" >&2; exit 3; }
  grep -qF "const V = '${version}';" goss.yaml || { echo "goss.yaml not updated" >&2; exit 3; }
  # both stages carry ARG VERSION
  [ "$(grep -c '^ARG VERSION=' Dockerfile)" = "$(grep -c "^ARG VERSION=${version}$" Dockerfile)" ] ||
    { echo "not every ARG VERSION line was bumped" >&2; exit 3; }
fi

echo "$version"
