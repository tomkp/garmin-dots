# Dot Face

A dot-matrix watch face for the Garmin Forerunner 165 (and 165 Music).
Everything is a dot on the AMOLED's true black, in white, grey and a hot
orange, set in a chunky 5×7 type.

![Awake](screenshots/awake.png) ![Always on](screenshots/always-on.png)

Awake, and always on, at the watch's 390 by 390.

**[tomkp.github.io/garmin-dots](https://tomkp.github.io/garmin-dots/)** · **[Install it](#install-it)** · [What it shows](#what-it-shows) · [Building it yourself](#building-it-yourself)

## Install it

You need the watch, its USB cable and a computer. It takes about two
minutes, and there's nothing to build.

Dot Face is also on its way to Garmin's Connect IQ store, where it's awaiting
approval. Until it's there, this is the way.

**1. Download the file for your watch**

| Your watch | Download |
|---|---|
| Forerunner 165 | [DotFace-fr165.prg](https://github.com/tomkp/garmin-dots/releases/latest/download/DotFace-fr165.prg) |
| Forerunner 165 Music | [DotFace-fr165m.prg](https://github.com/tomkp/garmin-dots/releases/latest/download/DotFace-fr165m.prg) |

Not sure which you have? The Music is the one that can store songs. The
model is on the box, and on the watch under Settings → System → About.

**2. Plug the watch into the computer**

- **Windows:** the watch shows up in File Explorer, like a USB stick.
- **Mac:** the watch doesn't show up in Finder. Install
  [OpenMTP](https://openmtp.ganeshrvel.com) (free), open it, and the watch
  appears on the right-hand side.

**3. Copy the file into the watch's `GARMIN/APPS` folder**

Drag the `.prg` file you downloaded into `GARMIN` → `APPS`. Then eject the
watch and unplug it.

**4. Choose it on the watch**

Hold the **UP** button → **Watch Face** → scroll to **Dot Face** and
select it.

That's it. There are no settings: 12 or 24 hours, the step goal and Always
On are the watch's own.

**Not there?** The usual cause is the file for the other model: delete it
from `GARMIN/APPS` and copy the right one. To
remove Dot Face, delete `DotFace-fr165.prg` (or `-fr165m`) from
`GARMIN/APPS` the same way you copied it.

## What it shows

| | What it shows |
|---|---|
| **Top** | Battery: a battery in dots, a cell lit for every eighth of charge, and the percentage. White; orange at 15% and under; green while it charges |
| **Middle** | The date (`SAT 03 OCT`) over the time in giant dots, 24-hour or 12-hour as the watch is set |
| **Under the rule** | **STEPS** today, green once you've reached the goal, and **HEART** rate, by a heart in orange dots: live from the wrist sensor, or the last reading in the watch's history |
| **Bottom** | **VO2 MAX**, the running figure from the watch's Performance Stats. It hardly changes, so it's in small dots |
| **Round the edge** | 60 dots that light up clockwise from 12 as the day's steps near their goal, all green once you're there. While the watch is awake a hot orange dot runs round the ring with the seconds |

A reading the watch doesn't have shows as dim `--`: heart rate with the watch
off your wrist, or VO2 max before the watch has worked one out (it needs
outdoor runs with heart rate).

The day and month are in English whatever the watch's language, as the 5×7
font only has ASCII.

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

## Building it yourself

You only need this to change the code. The scripts are for macOS.

### Set up Garmin's SDK (once)

```sh
brew install --cask connectiq-sdk-manager
```

Then open **SDK Manager** and:

1. sign in with a Garmin account (a free one will do);
2. under **SDKs**, download the latest Connect IQ SDK and set it as the
   current one;
3. under **Devices**, download **Forerunner 165** and **Forerunner 165
   Music**.

The SDK's compiler needs Java. If `java -version` finds none,
`brew install --cask temurin` installs one.

### Build it

```sh
git clone https://github.com/tomkp/garmin-dots.git
cd garmin-dots
scripts/build.sh           # bin/DotFace-fr165.prg, for the Forerunner 165
scripts/build.sh fr165m    # bin/DotFace-fr165m.prg, for the 165 Music
```

The first build makes `developer_key.der`, the key every build is signed
with. It's kept out of git. Keep a copy if you mean to put a build of your
own in the Connect IQ store, which only takes updates signed with the key
an app was first uploaded with.

Then copy `bin/DotFace-fr165.prg` to the watch as in [Install it](#install-it).

## Working on it

```sh
scripts/sim.sh         # the face on the simulator
scripts/sim.sh demo    # with made-up steps, heart rate and VO2 max, for screenshots
scripts/test.sh        # the unit tests, on the simulator
scripts/package.sh     # bin/DotFace.iq for the Connect IQ store
```

The simulator has walked no steps and has no VO2 max, so `sim.sh demo` builds
in `source/Demo.mc` in place of the watch's readings. On the simulator,
Settings → Display Mode → Always-On shows the always-on face, and Settings →
Time Display switches between 12 and 24 hours.

`scripts/icon.py` draws the launcher icon (it needs Pillow).

### How it's built

```
source/
  Dots.mc         the dot engine: palette, dot sizes, 5x7 text, rings,
                  dotted rules, ASCII-art sprites
  Font.mc         the 5x7 glyph table (Adafruit GFX's glcdfont)
  DotFaceView.mc  the face, awake and always on
  Readings.mc     battery, steps, heart rate and VO2 max from the watch
  Demo.mc         made-up readings for `sim.sh demo`
  Format.mc       the time, date and numbers as the face shows them
```

Each dot is an anti-aliased `fillCircle`, which comes to around 750 a frame
awake and uses about 11 kB of the 124 kB a watch face gets. Text is laid out
on a grid of dot centres. Letters and digits take five columns and a space
three; other punctuation takes only its lit columns, so the colon in the
time is one column wide rather than five.

## For agents

If you're an AI agent setting this up for someone, the short version:

- **What it is:** a Connect IQ watch face in Monkey C, for the devices `fr165`
  and `fr165m` only.
- **To install without building:** download `DotFace-fr165.prg` or
  `DotFace-fr165m.prg` from
  `https://github.com/tomkp/garmin-dots/releases/latest/download/` and copy it
  to `GARMIN/APPS` on the watch, which mounts over MTP (not as a disk on
  macOS).
- **To build:** macOS, with Garmin's SDK Manager, an SDK and both devices
  downloaded, and Java. `scripts/build.sh [fr165|fr165m]` writes
  `bin/DotFace-<device>.prg`; `scripts/test.sh` runs the unit tests on the
  simulator; `scripts/sim.sh demo` runs it there with made-up data.
- **Don't** commit `developer_key.der`, which `scripts/key.sh` makes on the
  first build.
- **Settings:** none.

## See also

[Pacer](https://github.com/tomkp/garmin-pacer), a data field for races on
the same watch.

## Licence

[MIT](LICENSE). The 5×7 font is from the Adafruit GFX Library, under the BSD
licence in [THIRD-PARTY-NOTICES](THIRD-PARTY-NOTICES).
