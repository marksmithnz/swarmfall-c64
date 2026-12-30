@echo off
rem Needs x64sc on the PATH, or edit the line below to point at your VICE folder
x64sc -controlport1device 3 -mouse -autostartprgmode 1 -autostart "%~dp0swarmfall.prg"
