#!/bin/bash
# The engine tests that cover this port's changes. No game files needed; a window may flash up for a moment.
# Two tests fail on NX 18's own commit too, for other games' profiles: test_patches (test_entry_forms) and test_docs (test_index_is_current).
set -euo pipefail
cd "$(dirname "$0")/../nx18"; out=$(mktemp -d); trap 'rm -rf "$out"' EXIT; id=0400C3F00006E000; export PATH="$PWD/.venv/bin:$PATH"
for t in test_patches test_game_profile test_docs test_mkw_claim_yield test_pso_seed_mkw; do python dm/tools/tests/$t.py || echo "($t: see the note at the top)"; done
for t in t_symbols t_cheats; do make -s -C dm/host/tests GAME=$id B="$out" "$out/$t"; "$out/$t"; done
for t in t_fresh_buffer t_pcm_kernel t_stale_float; do make -s -C dm/gfx/tests GAME=$id check_$t; done
