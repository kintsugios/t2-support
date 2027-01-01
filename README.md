# t2-support

Packages that make the hardware of Macs with a T2 chip work better in KintsugiOS.

| Folder | Package | What it does |
|---|---|---|
| `touchbar/` | `kintsugios-t2-touchbar` | Connects the Touch Bar display to its driver again when the first attempt at boot times out |
| `dsp/` | `t2-dsp` | Speaker and microphone profiles of KAIT2EN, adapted to the t2linux kernel |

## Touch Bar

On some T2 Macs (seen on MacBookPro16,2, Linux 7.4) `appletbdrm` fails at boot with
`Failed to get display information` and error -110, and the Touch Bar stays dark
([t2linux/wiki#729](https://github.com/t2linux/wiki/issues/729)). Binding the driver once more later works.
A udev rule starts a service that does this until the display answers, at most 12 times, 3 seconds
apart, and then starts `tiny-dfr`. Remove the package once the driver waits by itself.

Build: `cd touchbar && dpkg-buildpackage -us -uc -b`

## Audio profiles

`dsp/build.sh <output directory>` fetches a fixed commit of
[KaiT2en-Fedora](https://github.com/kaiT2en/KaiT2en-Fedora), applies the patches in `dsp/` and builds the package.
The result is a modified version, based on KAIT2EN, and not made or endorsed by that project.

- The udev rule also matches `t2bce_audio`, the audio driver of the t2linux kernel.
- `libspa-0.2-modules-extra` is a dependency. Without it PipeWire does not start with these profiles.

The profiles are Copyright (C) 2026 André Eikmeyer, KAIT2EN, GPL-3.0-or-later with the additional terms in
the `LICENSING.md` of that repository, which the package contains.
