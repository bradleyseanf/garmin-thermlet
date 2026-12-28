# Reading the sensor

[Thermlet on Connect IQ](https://apps.garmin.com/apps/6cdc0493-a0ca-4983-b8e7-6560962c509d) is awaiting review. The link may not open yet. Once available, install it and sync your watch in Garmin Connect. Open Thermlet from the watch app list.

![Thermlet showing the age of a watch sample and separate Garmin weather on a simulator](images/check-now.png)

Select **Check now** or press **Start**. Thermlet shows **Checking** with animated dots while it requests a sensor reading for up to six seconds. The reading appears automatically when the watch supplies a value; you do not need to close and reopen Thermlet. Select **Check again** (or press **Start**) to request another reading from this screen. **Done** or **Back** returns to the chart; **Cancel** stops a pending check. The watch controls when the sensor samples, so consecutive checks may return the same temperature. A connected temperature accessory may supply the value.

| Label | Meaning |
| --- | --- |
| Sensor | The watch supplied a value during this check. It has no measurement timestamp. |
| Last sample | The sensor didn’t respond. Thermlet shows a stored value less than 24 hours old and its age. |
| No reading | No sensor value or recent sample is available. |
| Weather | A separate Garmin Weather report less than two hours old. It may refer to a different location. |

## Explore your history

Tap the number to change units. Swipe sideways to switch between 1, 6 and 24 hours. Tap the sample age for highs, lows and **Room check**.

On watches with buttons, press **Up** or **Down** on the chart to change the range. On the reading or range screen either button switches units. Hold **Menu** for the range and **Room check**. **Start** follows the action shown on screen. **Back** closes the current view.

The watch starts in your preferred units and remembers subsequent changes. The ranges are rolling windows ending now. Tap a point for its age and value and tap it again to return to the latest sample.

## Estimating the room temperature

The [Venu 4 owner's manual](https://www8.garmin.com/manuals/webhelp/GUID-2CF5620C-E585-4E0A-9CC3-9565533EEE4D/EN-US/GUID-6E06604B-869D-4F27-9BD0-4916C177E215.html) advises removing the watch for 20 to 30 minutes. Keep it away from sunlight, heaters and the charger. Start **Room check** after taking the watch off. Thermlet can’t detect whether you’re wearing it or measure body temperature.

You can close the app during the countdown. Reopen it after 25 minutes. A result requires a sample recorded after that point, less than ten minutes old. If Garmin hasn’t recorded one yet, keep the watch off and check again. The check expires an hour after you start it.

## Privacy

Thermlet reads temperature history and requests sensor values on the watch. Garmin supplies cached weather on supported watches. Thermlet saves only your units, chart range and room check start time. It makes no network or GPS requests.

[Privacy policy](https://bradleyseanf.github.io/fieldpin-ios/privacy/)
