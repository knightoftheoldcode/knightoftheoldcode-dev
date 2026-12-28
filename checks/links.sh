#!/usr/bin/env bash
# Checks every link in the built site with lychee: pages, files and #fragments.
#   checks/links.sh             links within the site only, so other sites can't fail a PR
#   checks/links.sh --external  links to other sites too (the weekly run)
# Downloads lychee into tmp/ (Linux x86_64). Pinned to a release and its SHA256; bump both.
set -euo pipefail
cd "$(dirname "$0")/.."

version=0.25.0
sha256=740b9737c542a8fb3f78e1c56542b72963b510c7183c2af15730d6f050d6481f
name=lychee-x86_64-unknown-linux-gnu
lychee="tmp/lychee-$version/$name/lychee"

if [ ! -x "$lychee" ]; then
  mkdir -p "tmp/lychee-$version"
  curl -fsSLo "tmp/lychee-$version.tar.gz" \
    "https://github.com/lycheeverse/lychee/releases/download/lychee-v$version/$name.tar.gz"
  echo "$sha256  tmp/lychee-$version.tar.gz" | sha256sum -c -
  tar -xzf "tmp/lychee-$version.tar.gz" -C "tmp/lychee-$version"
fi

if [ ! -f output/index.html ]; then
  echo "No pages in output/. Run bin/bridgetown deploy first." >&2
  exit 1
fi

args=(--no-progress --include-fragments --root-dir "$PWD/output" --index-files index.html)
if [ "${1:-}" = "--external" ]; then
  # LinkedIn answers every script with an error, so its links need a person.
  args+=(--max-retries 3 --exclude '^https://www\.linkedin\.com/')
else
  args+=(--offline)
fi
"$lychee" "${args[@]}" 'output/**/*.html'
