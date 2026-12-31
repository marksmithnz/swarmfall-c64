@echo off
rem Needs Python 3 and the ACME assembler on the PATH
rem The mothership and the title are programs of their own, packed inside the main one: two passes
python gfx.py && python speech\mkspeech.py && acme -DFIRST=1 -l build\labels.txt swarmfall.asm && acme boss.asm && acme title.asm && python pack.py boss 2176 && python pack.py title 2832 && acme swarmfall.asm && copy /y build\swarmfall.prg .
