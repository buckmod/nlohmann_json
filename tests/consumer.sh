#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
repo=$PWD
compiler=${1:-clang}
work=$(mktemp -d)
cleanup() {
    if [[ -d $work/app/buck-out ]]; then
        (cd "$work/app" && ./buck2 kill) || true
    fi
    rm -rf "$work"
}
trap cleanup EXIT

copier copy --trust --defaults --vcs-ref v0.7.2 gh:buckmod/buck2-cpp-starter "$work/app"
cd "$work/app"
mkdir -p vendor/nlohmann_json tests
cp -R "$repo"/{.buckconfig,.buckconfig.d,BUCK,MODULE.bzl,tests} vendor/nlohmann_json/
cp "$repo/tests/consumer.BUCK" tests/BUCK
cp "$repo"/tests/*.cc tests/
./buckmod add buckmod/nlohmann_json --path vendor/nlohmann_json --yes
./buck2 mod check
./buck2 targets nlohmann_json//: > "$work/targets"
if grep -Eq '//:(test_data|test-|bin-|abi-)' "$work/targets"; then
    echo "The consumer loaded upstream tests" >&2
    exit 1
fi
./buck2 test //tests: -c "cxx.compiler=$compiler" -m no_symbols -j "${JOBS:-4}" --keep-going
