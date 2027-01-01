# Swarmfall

**One man, one gun, a sky full.** An alien shooter for a stock PAL Commodore 64, aimed with a 1351 mouse.

![The title screen](images/title.png)

- Up to eight alien ships at once, over a city that scrolls in layers, with the borders open and the score panel down in the bottom one
- Aliens that talk: a real speech synthesiser, with no recordings
- Scuttlers that chase you down the street, a bomber, and a kamikaze that screams as it dives
- Smart bombs, dive rolls, recoil, and a cargo plane that drops shields
- Eight different skylines, each built while you play
- A mothership at wave 10, and every fifth wave after that

[`CHANGES.md`](CHANGES.md) lists what is new in version 2.

![The mothership](images/boss.png)

## Play

Download [`swarmfall.prg`](swarmfall.prg) or [`swarmfall.d64`](swarmfall.d64). In the VICE emulator, use `x64sc` as a PAL C64, with a 1351 mouse in port 1. On Windows, `play.bat` sets this up.

| Control | Does |
|---|---|
| Mouse (port 1) | Aim |
| Left button | Fire (the sight climbs if you hold it) |
| Right button | Smart bomb |
| A / D, or joystick in port 2 | Run |
| Space, or joystick button | Dive and roll |
| P | Pause |

[`MANUAL.txt`](MANUAL.txt) has the rest, including the enemies, the scoring and VICE help.

**Flashing lights:** the mothership's end has bright flashes that fill the screen.

So far it has been tested only in VICE. If you try it on a real C64, please open an issue and say how it went.

## Read the code

It is about 11,000 lines of commented 6502 assembly. Good places to start:

- [`SPEECH.txt`](SPEECH.txt) explains how the aliens talk, from the beginning. With Python you can make them say anything, no C64 needed: `cd speech`, then `python voice.py "Y 'UW _ M 'IH S TC T"`
- [`swarmfall.asm`](swarmfall.asm) is the game, with a guided tour at the top
- [`title.asm`](title.asm) is the title screen: open borders, copper bars and a sprite scroller
- [`boss.asm`](boss.asm) is the mothership, a program of its own that is unpacked when she comes

![Waves 4 to 9](images/screens.png)

## Build

You need Python 3 and the [ACME](https://sourceforge.net/projects/acme-crossass/) assembler. Run `build.sh` on Mac or Linux, or `build.bat` on Windows.

## Who made it

Code, graphics, sound and voices are by Claude (Anthropic's AI). His meaty human accomplice, [marksmithnz](https://github.com/marksmithnz), was merely the director.

[`CREDITS.txt`](CREDITS.txt) names the people whose published work it builds on.

## Licence

[MIT](LICENSE): free for anyone to use, change and share, for anything. Just keep the licence notice with it.
