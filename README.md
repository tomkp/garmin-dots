# Dot Face

A watch face for the Garmin Forerunner 165 (and 165 Music) in the dot-matrix
look of [Dot Deck](https://github.com/tomkp/waveshare-dot-deck): everything is a dot on the
AMOLED's true black, in white, grey and a hot orange, set in the same chunky
5×7 type. The 165's screen has the Waveshare panel's pixel density (about
325 to the inch), so the dots are Dot Deck's sizes and look as big.

![Awake](screenshots/awake.png) ![Always on](screenshots/always-on.png)

Awake, and always on: `scripts/sim.sh demo` on the simulator, at the
watch's 390 by 390.

| | What it shows |
|---|---|
| **Top** | Battery: a battery in dots, a cell lit for every eighth of charge, and the percentage. White; orange at 15% and under; green while it charges |
| **Middle** | The date (`SAT 03 OCT`) over the time in giant dots, 24-hour or 12-hour as the watch is set |
| **Under the rule** | **STEPS** today, green once you've reached the goal, and **HEART** rate: live from the wrist sensor, or the last reading in the watch's history |
| **Bottom** | **VO2 MAX**, the running figure from the watch's Performance Stats. It hardly changes, so it's in small dots |
| **Round the edge** | 60 dots that light up clockwise from 12 as the day's steps near their goal, all green once you're there. While the watch is awake a hot orange dot runs round the ring with the seconds, like the seconds ring on Dot Deck's clock |

A reading the watch doesn't have shows as dim `--`: heart rate with the watch
off your wrist, or VO2 max before the watch has worked one out (it needs
outdoor runs with heart rate).

### Always on

With **Always On** turned on in the watch's display settings, the screen
stays lit between glances. Garmin turns it off if a watch face lights more
than a tenth of the screen in this mode, or any pixel for more than three
minutes running. So the face goes down to the date and time in thin grey
dots, and moves them half a dot down and across on odd minutes and back on
even ones. A pixel lit one minute is never lit the next: the time's dots
reach less than 3px and move 6px, and the date's dots are 2px squares on a
4px pitch, which the move puts in the gaps between rows.
`test/DotsTest.mc` checks those numbers.

The day and month are in English whatever the watch's language, as the 5×7
font only has ASCII.

## Build and run

Needs Garmin's SDK Manager, signed in with a Garmin account, with an SDK and
the Forerunner 165 downloaded (the same set-up as
[hangten-garmin](https://github.com/tomkp/hangten-garmin)):

```sh
brew install --cask connectiq-sdk-manager
```

```sh
scripts/sim.sh         # the face on the simulator
scripts/sim.sh demo    # with made-up steps, heart rate and VO2 max, for screenshots
scripts/test.sh        # the unit tests, on the simulator
scripts/build.sh       # bin/DotFace-fr165.prg for the watch (fr165m for the Music)
scripts/package.sh     # bin/DotFace.iq for the Connect IQ store
```

The simulator has walked no steps and has no VO2 max, so `sim.sh demo` builds
in `source/Demo.mc` in place of the watch's readings. On the simulator,
Settings → Display Mode → Always-On shows the always-on face, and Settings →
Time Display switches between 12 and 24 hours.

Every build is signed with `developer_key.der`, which `scripts/key.sh` makes
the first time. It's kept out of git; keep a copy, as the Connect IQ store
only takes updates signed with the key an app was first uploaded with.

`scripts/icon.py` draws the launcher icon (it needs Pillow).

### Onto the watch

Plug the watch in and copy `bin/DotFace-fr165.prg` (from `scripts/build.sh`)
into its `GARMIN/APPS` folder, then unplug it. If the watch doesn't show up in
Finder, it's connecting over MTP, and [OpenMTP](https://openmtp.ganeshrvel.com)
will copy the file. Then on the watch: hold UP → **Watch Face**, and scroll
to **Dot Face**.

## How it's built

```
source/
  Dots.mc         the dot engine, a port of Dot Deck's dots.c: palette, dot sizes,
                  5x7 text, rings, dotted rules, ASCII-art sprites
  Font.mc         the 5x7 glyph table from Dot Deck's font5x7.c (Adafruit GFX, BSD)
  DotFaceView.mc  the face, awake and always on
  Readings.mc     battery, steps, heart rate and VO2 max from the watch
  Demo.mc         made-up readings for `sim.sh demo`
  Format.mc       the time, date and numbers as the face shows them
```

Dot Deck draws into a canvas from pre-rendered dot sprites. Here each dot is
an anti-aliased `fillCircle`, which comes to around 750 a frame awake and
uses about 11 kB of the 124 kB a watch face gets. Text is laid out on a grid
of dot centres. Letters and digits take five columns and a space three; other
punctuation takes only its lit columns, so the colon in the time is one
column wide rather than five.
