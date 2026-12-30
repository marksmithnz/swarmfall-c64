#!/bin/sh
# Needs Python 3 and the ACME assembler on the PATH.
# The mothership is a program of its own, packed inside the main one, so it takes two passes.
set -e
cd "$(dirname "$0")"
python3 gfx.py
python3 speech/mkspeech.py
acme -DFIRST=1 -l build/labels.txt swarmfall.asm
acme boss.asm
python3 pack.py
acme swarmfall.asm
cp build/swarmfall.prg .
