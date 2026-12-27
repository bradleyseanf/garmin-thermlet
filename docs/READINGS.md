# Reading the sensor

![Room check instructions on the 45 mm simulator](images/room.png)

Garmin records watch temperature on its own schedule. Thermlet asks [SensorHistory](https://developer.garmin.com/connect-iq/api-docs/Toybox/SensorHistory.html#getTemperatureHistory-instance_function) for those samples, most recent first. Opening the app or pressing the upper button refreshes the history. Neither action forces a new measurement. A blank section means there were no samples for that part of the window.

The watch starts in your preferred units and remembers subsequent changes. The ranges are rolling windows ending now. Tap a point for its age and value and tap it again to return to the latest sample.

## Estimating the room temperature

The [Venu 4 owner's manual](https://www8.garmin.com/manuals/webhelp/GUID-2CF5620C-E585-4E0A-9CC3-9565533EEE4D/EN-US/GUID-6E06604B-869D-4F27-9BD0-4916C177E215.html) advises removing the watch for 20 to 30 minutes. Keep it away from sunlight, heaters and the charger. Start Room check only after taking the watch off. It doesn't detect whether you're wearing it.

You can close the app during the countdown. Reopen it after 25 minutes. A result requires a sample recorded after that point, less than ten minutes old. If Garmin hasn't recorded one yet, keep the watch off and check again. The check expires an hour after you start it.

## Privacy

All readings stay on the watch. The sole permission is Sensor History. Thermlet saves only your units, chart range and room check start time. No network access, location, advertising or analytics.
