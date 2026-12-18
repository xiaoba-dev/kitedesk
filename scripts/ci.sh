#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-}" in
  check)
    git diff --check
    python3 -B scripts/test_ci_guard.py
    ruby scripts/check_workflow.rb
    bash -n scripts/build.sh
    python3 -B scripts/check_community.py
    ;;
  mac)
    unset KITE_MAC_TEST KITE_LOCAL_TEST KITE_TEST_ROOT KITE_STAGE
    swift build --disable-automatic-resolution
    swift test --disable-automatic-resolution
    ;;
  *) echo "Usage: bash scripts/ci.sh check|mac" >&2; exit 2 ;;
esac
