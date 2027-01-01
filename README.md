# t2-support

Packages that make the hardware of Macs with a T2 chip work better in KintsugiOS.

| Folder | Package | What it does |
|---|---|---|
| `touchbar/` | `kintsugios-t2-touchbar` | Resets the Touch Bar and connects its display again when the first attempt at boot times out |
| `dsp/` | `kintsugios-t2-dsp` | Speaker and microphone profiles of KAIT2EN, adapted to the t2linux kernel |

## Touch Bar

On some T2 Macs (seen on MacBookPro16,2, Linux 7.4) `appletbdrm` fails at boot with
`Failed to get display information` and error -110, and the Touch Bar stays dark
([t2linux/wiki#729](https://github.com/t2linux/wiki/issues/729)). Binding the driver again does not help,
however long one waits; it works right after a reset of the USB device `05ac:8302`. Suspend does such a reset,
which is why the Touch Bar can come back after waking up. A udev rule starts a service that resets and binds
until the display answers, at most 12 times, and then starts `tiny-dfr`. Remove the package once the driver
handles this itself.

## Audio profiles

`dsp/build.sh <output directory>` fetches a fixed commit of
[KaiT2en-Fedora](https://github.com/kaiT2en/KaiT2en-Fedora), applies the patches in `dsp/` and builds the package.
The result is a modified version, based on KAIT2EN, and not made or endorsed by that project.

- The package has a name of its own. The repository of the T2 kernel has a `t2-dsp` too, which looks for another
  audio driver and so does nothing with that kernel.
- The udev rule also matches `t2bce_audio`, the audio driver of the t2linux kernel.
- A service chooses the profile at boot, since KintsugiOS is one image for all computers. Without a matching
  Mac nothing is active.
- The speakers show up once, with the name macOS gives them. The unprocessed output is hidden; its volume is
  locked, since nobody could see or change it.
- The speakers rank below USB outputs, so a dock stays the default.
- `libspa-0.2-modules-extra` is a dependency. Without it PipeWire does not start with these profiles.

The profiles are Copyright (C) 2026 André Eikmeyer, KAIT2EN, GPL-3.0-or-later with the additional terms in
the `LICENSING.md` of that repository, which the package contains.

## Build

`tools/build-deb.sh <output directory>` builds both packages on Ubuntu 26.04. The newest ones are in the release
"packages".

## License

BSD-3-Clause, except `dsp/*.patch` and the package `kintsugios-t2-dsp`, which are GPL-3.0-or-later like the code they change.
