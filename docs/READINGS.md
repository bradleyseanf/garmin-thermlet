# Reading the sensor

![Thermlet showing the age of a watch sample and separate Garmin weather on a simulator](images/check-now.png)

Select **Check now** or press **Start**. Thermlet briefly requests the [temperature sensor](https://developer.garmin.com/connect-iq/api-docs/Toybox/Sensor.html#getInfo-instance_function) and stops listening on success, after six seconds or when you leave. Firmware controls when the sensor samples. A connected temperature accessory may provide the value.

| Label | Meaning |
| --- | --- |
| Sensor | The watch supplied a value during this check. It has no measurement timestamp. |
| Last sample | The sensor feed was unavailable. The reading comes from [watch history](https://developer.garmin.com/connect-iq/api-docs/Toybox/SensorHistory.html#getTemperatureHistory-instance_function), with the original age. |
| Weather | A separate [Garmin weather observation](https://developer.garmin.com/connect-iq/api-docs/Toybox/Weather.html#getCurrentConditions-instance_function) under two hours old. It may come from another location. |

On watches with buttons, press **Up** or **Down** on the chart to change the range. On the reading or range screen either button switches units. Hold **Menu** for the range and **Room check**. **Start** follows the action shown on screen. **Back** closes the current view.

The watch starts in your preferred units and remembers subsequent changes. The ranges are rolling windows ending now. Tap a point for its age and value and tap it again to return to the latest sample.

## Estimating the room temperature

The [Venu 4 owner's manual](https://www8.garmin.com/manuals/webhelp/GUID-2CF5620C-E585-4E0A-9CC3-9565533EEE4D/EN-US/GUID-6E06604B-869D-4F27-9BD0-4916C177E215.html) advises removing the watch for 20 to 30 minutes. Keep it away from sunlight, heaters and the charger. Start Room check only after taking the watch off. It doesn't detect whether you're wearing it.

You can close the app during the countdown. Reopen it after 25 minutes. A result requires a sample recorded after that point, less than ten minutes old. If Garmin hasn't recorded one yet, keep the watch off and check again. The check expires an hour after you start it.

## Privacy

All readings stay on the watch. The Sensor and Sensor History permissions let Thermlet request a temperature and read the chart. Garmin supplies cached weather on supported watches. Thermlet saves only your units, chart range and room check start time. No network access, location, advertising or analytics.
