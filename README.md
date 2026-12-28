![Thermlet watch temperature history on a Garmin Venu 4](docs/images/banner.png)

Check the temperature on your Garmin and explore up to 24 hours of readings. Thermlet works without a phone or account.

**[Find your watch](https://bradleyseanf.github.io/fieldpin-ios/watches/)** &nbsp; [All supported models](https://github.com/bradleyseanf/garmin-thermlet/releases/latest/download/Thermlet-Watches.zip)

## Install

Unzip the download. Find your exact watch and case size in **Start here.txt**. Open its folder and copy only `THERMLET.PRG` into `GARMIN/APPS` over USB. Disconnect to finish. On Mac, try [OpenMTP](https://openmtp.ganeshrvel.com/) if Finder doesn’t show the watch.

Venu 4 owners can also download the [41 mm](https://github.com/bradleyseanf/garmin-thermlet/releases/latest/download/Thermlet-41mm.prg) or [45 mm](https://github.com/bradleyseanf/garmin-thermlet/releases/latest/download/Thermlet-45mm.prg) file directly. Rename it `THERMLET.PRG` before copying.

## Take a reading

Choose **Check now** or press **Start**. **Sensor** shows the current sensor value when Garmin provides one. **Last sample** shows a stored reading and its age. **Weather** is a separate, recent report from Garmin when available.

Tap the number to change units. Swipe sideways for 1, 6 or 24 hours. Tap the graph to inspect a reading.

Tap the sample age or hold **Menu** for highs, lows and **Room check**. Take the watch off, start the timer and leave it in the shade. Return after 25 minutes.

The sensor measures the watch itself. Wrist heat affects it. Use [Garmin Connect](https://support.garmin.com/en-US/?faq=RDXq6E5Iaq9rD1l1kTObf6) for overnight skin temperature changes. Thermlet can't measure body temperature.

[How it works](docs/READINGS.md) &nbsp; [Build from source](docs/DEVELOPMENT.md) &nbsp; [MIT](LICENSE)
