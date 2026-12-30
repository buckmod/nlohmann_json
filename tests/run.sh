#!/usr/bin/env bash
set -euo pipefail
# The regression suite writes test.json in its working directory.
binary=$(realpath "$1")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
ln -s "$(realpath "$2")" "$work/data"
shift 2
cd "$work"
"$binary" "$@"
