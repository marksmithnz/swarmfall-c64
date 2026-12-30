"""The sounds of speech, as this synthesiser understands them. The names are ARPABET.

F1 F2 F3    the three formants: the resonances of the mouth, in hertz
A1 A2 A3    how strong each is, 0-15
N  FN FLIP  hiss: how strong (0 = none), its pitch, and samples between its random flips
DUR         length, in frames of 8 thousandths of a second
GLIDE       how fast the mouth gets here: 0 at once, 1 half the way each frame, 2 a quarter

The vowels began as the average male voice in Peterson and Barney's study of 1952, and the
consonants as textbook values and guesses. A program then nudged all of them at random,
over and over, keeping whatever made a speech recogniser (PocketSphinx) understand the
taunts more often. B, D, G, P, T, K are in two parts: a silence with the mouth closed, then the pop."""
P={
#       F1   F2   F3  A1 A2 A3   N   FN FLIP DUR GLIDE     as in
'IY' :( 267,2363,2850, 12,10, 6,   0,   0, 1,  15, 2),    # fIlthY: "ee"
'IH' :( 379,1990,2506, 10,10, 7,   0,   0, 1,   9, 2),    # wIll
'EH' :( 550,1806,2480, 14,10, 7,   0,   0, 1,  11, 2),    # rEd
'AE' :( 672,1812,2283, 15,10, 5,   0,   0, 1,  15, 2),    # mAn
'AA' :( 740,1145,2440, 15,11, 5,   0,   0, 1,  14, 2),    # fAther, dIE
'AH' :( 640,1311,2353, 15,11, 3,   0,   0, 1,  11, 2),    # rUn
'AO' :( 555, 776,2365, 15, 6, 4,   0,   0, 1,  15, 2),    # All
'UH' :( 500,1015,1963, 15,12, 6,   0,   0, 1,  12, 2),    # bOOk
'UW' :( 323, 900,2138, 14,10, 3,   0,   0, 1,  14, 2),    # dOOm
'ER' :( 436,1352,1687, 14,11, 9,   0,   0, 1,  13, 2),    # surrendER
'AX' :( 509,1553,2559, 12, 8, 4,   0,   0, 1,   7, 2),    # the A in About
'IX' :( 400,1727,2270,  9, 8, 8,   0,   0, 1,   9, 2),    # the E in rosEs
'L'  :( 367,1106,2641, 10, 7, 4,   0,   0, 1,   9, 2),    # Little
'R'  :( 346,1145,1478, 14,11, 6,   0,   0, 1,   7, 2),    # Run
'W'  :( 293, 617,2200, 13, 5, 3,   0,   0, 1,   8, 2),    # We
'Y'  :( 270,2200,2850, 10, 4, 4,   0,   0, 1,   9, 2),    # You
'M'  :( 231,1032,2204, 11, 5, 2,   0,   0, 1,   6, 1),    # huMan
'N'  :( 250,1500,2400, 13, 1, 2,   0,   0, 1,  10, 1),    # maN
'NG' :( 249,1937,2393, 12, 6, 2,   0,   0, 1,   8, 1),    # beloNG
'V'  :( 237,1059,2044,  7, 3, 1,   1,2000, 1,   9, 1),    # oVer
'DH' :( 260,1400,2500,  9, 4, 5,   1,2325, 1,   9, 1),    # THe
'Z'  :( 242,1815,2734,  8, 2, 3,   9,2887, 2,   8, 1),    # iS
'F'  :( 344,1159,2185,  0, 0, 0,   5,1825, 1,  16, 1),    # Filthy
'TH' :( 387,1449,2683,  0, 0, 0,   2,2689, 1,  11, 1),    # filTHy
'S'  :( 300,1700,2546,  0, 0, 0,  15,2841, 3,  13, 1),    # Stop
'SH' :( 311,1900,2547,  0, 0, 0,  13,1969, 3,  16, 1),    # SHield
'HH' :( 510,1585,2569,  0, 0, 0,   7,1254, 1,   6, 1),    # Human
'BC' :( 193, 700,2103,  6, 0, 0,   0,   0, 1,   7, 0),    # (closed lips before B)
'B'  :( 300, 956,2352, 11, 3, 6,   2,1000, 1,   2, 1),    # Bag
'DC' :( 188,1694,2646,  5, 0, 0,   0,   0, 1,   8, 0),    # (before D)
'D'  :( 299,1750,2630,  7, 6, 8,   7,2600, 2,   2, 1),    # Die
'GC' :( 207,1771,2328,  4, 0, 0,   0,   0, 1,   4, 0),    # (before G)
'G'  :( 300,2115,2301, 10,10, 6,   4,1823, 2,   4, 1),    # Game
'PC' :( 288, 698,2269,  0, 0, 0,   0,   0, 1,   6, 0),    # (before P)
'P'  :( 445, 964,2257,  0, 0, 0,  10, 954, 1,   2, 0),    # Prepare
'TC' :( 308,1750,2650,  0, 0, 0,   0,   0, 1,   8, 0),    # (before T)
'T'  :( 368,1895,2417,  0, 0, 0,   8,2354, 2,   3, 0),    # sTop
'KC' :( 312,1859,2484,  0, 0, 0,   0,   0, 1,   8, 0),    # (before K)
'K'  :( 420,1903,2315,  0, 0, 0,  15,1700, 2,   7, 0),    # weaK
'CC' :( 300,1900,2553,  0, 0, 0,   0,   0, 1,   4, 0),    # (before CH)
'CH' :( 306,1900,2568,  0, 0, 0,  12,1980, 3,   7, 0),    # CHurch
'JC' :( 216,1789,2630,  5, 0, 0,   0,   0, 1,   9, 0),    # (before JH)
'JH' :( 269,1856,2378,  6, 3, 1,   9,2154, 3,   8, 1),    # Judge
'_'  :( 543,1545,2476,  0, 0, 0,   0,   0, 1,   8, 0),    # (pause)
}
