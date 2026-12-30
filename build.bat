@echo off
rem Needs Python 3 and the ACME assembler on the PATH
rem The mothership is a program of its own, packed inside the main one, so it takes two passes
python gfx.py && python speech\mkspeech.py && acme -DFIRST=1 -l build\labels.txt swarmfall.asm && acme boss.asm && python pack.py && acme swarmfall.asm && copy /y build\swarmfall.prg .
